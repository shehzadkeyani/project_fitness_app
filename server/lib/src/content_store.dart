import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart';

import 'api_error.dart';
import 'food_store.dart';

enum ContentRole { owner, editor, reviewer }

/// Someone signed in to the content manager.
typedef Manager = ({String email, ContentRole role});

const _maxDraftChars = 20000;

/// What the content manager can change. Each kind has its own ids.
enum ContentKind {
  exercise('exercises', 'A trainer must confirm the safety answers'),
  recipe('recipes', 'A dietitian must confirm the diet answers');

  const ContentKind(this.path, this.checkNeeded);

  /// How addresses name it.
  final String path;
  final String checkNeeded;

  static ContentKind? fromPath(String? path) =>
      values.where((k) => k.path == path).firstOrNull;

  Set<String> get builtInIds => switch (this) {
    exercise => builtInExercises.keys.toSet(),
    recipe => builtInRecipes.keys.toSet(),
  };

  Map<String, dynamic>? builtIn(String id) => switch (this) {
    exercise => switch (builtInExercises[id]) {
      null => null,
      final e => exerciseToJson(e),
    },
    recipe => switch (builtInRecipes[id]) {
      null => null,
      final r => recipeToJson(r),
    },
  };

  /// The answers that decide who gets it. Throws [InvalidRecord] when [json]
  /// is not finished.
  String safety(Object? json) => switch (this) {
    exercise => safetyOf(exerciseFromJson(json)),
    recipe => recipeSafety(recipeFromJson(json)),
  };

  /// How the history names an item.
  String item(String id) => this == exercise ? id : 'recipe:$id';
}

/// Exercises and recipes as the content manager edits them and as apps receive them.
/// Its database role cannot read anyone's health data.
class ContentStore {
  ContentStore(this._pool, {String? owner, DateTime Function()? now})
    : _owner = owner?.trim().toLowerCase(),
      _now = now ?? DateTime.now;

  final Pool<void> _pool;

  /// The address that is always an owner, from the server's settings.
  final String? _owner;
  final DateTime Function() _now;

  /// The version whose content this process uses.
  int? _loaded;

  Future<T> _run<T>(Future<T> Function(TxSession tx) body) =>
      _pool.runTx((tx) async {
        await tx.execute('set local role fitness_content');
        return body(tx);
      });

  static Future<List<Map<String, dynamic>>> _rows(
    Session s,
    String sql, [
    Map<String, Object?> values = const {},
  ]) async => [
    for (final r in await s.execute(Sql.named(sql), parameters: values))
      r.toColumnMap(),
  ];

  String get _time => formatInstant(_now());

  // People

  Future<ContentRole?> roleOf(String email) async {
    final address = email.toLowerCase();
    if (address == _owner) return ContentRole.owner;
    final rows = await _run(
      (tx) => _rows(tx, 'select role from content.people where email = @e', {
        'e': address,
      }),
    );
    return rows.isEmpty
        ? null
        : ContentRole.values.byName(rows.single['role'] as String);
  }

  Future<List<Map<String, Object?>>> people() => _run((tx) async {
    final rows = await _rows(
      tx,
      'select email, role from content.people order by email',
    );
    return [
      if (_owner != null) {'email': _owner, 'role': 'owner', 'fixed': true},
      for (final r in rows)
        if (r['email'] != _owner) {...r, 'fixed': false},
    ];
  });

  Future<void> setPerson(Manager who, String email, ContentRole? role) => _run((
    tx,
  ) async {
    final address = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(address) ||
        address.length > 254) {
      throw const ApiError(400, 'invalid_request', 'Enter an email address');
    }
    if (address == _owner || address == who.email) {
      throw const ApiError(
        400,
        'invalid_request',
        'You cannot change your own role',
      );
    }
    if (role == null) {
      await _rows(tx, 'delete from content.people where email = @e', {
        'e': address,
      });
    } else {
      await _rows(
        tx,
        'insert into content.people values (@e, @r, @w, @t::timestamptz) '
        'on conflict (email) do update set role = excluded.role',
        {'e': address, 'r': role.name, 'w': who.email, 't': _time},
      );
    }
    await _note(
      tx,
      who,
      role == null ? 'removed person' : 'made ${role.name}',
      address,
    );
  });

  // What apps see

  /// Everything published, or null when [known] is already the latest.
  Future<Map<String, Object?>?> published({int? known}) =>
      _run((tx) => _published(tx, known));

  Future<Map<String, Object?>?> _published(TxSession tx, int? known) async {
    final version =
        (await _rows(tx, 'select version from content.state')).single['version']
            as int;
    if (version == known) return null;
    final live = await _rows(
      tx,
      'select e.kind, v.data from content.items e join content.versions v '
      'on v.kind = e.kind and v.item_id = e.id and v.version = e.live_version '
      'order by e.id',
    );
    List<Map<String, dynamic>> data(ContentKind kind) => [
      for (final r in live)
        if (r['kind'] == kind.name) r['data'] as Map<String, dynamic>,
    ];
    final exercises = data(ContentKind.exercise);
    final videos = {for (final e in exercises) ?e['video'] as String?};
    final files = videos.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _rows(
            tx,
            'select id::text, final_bytes, source, license '
            'from content.videos where id = any(@ids::uuid[]) order by id',
            {'ids': videos.toList()},
          );
    final hidden = await _rows(
      tx,
      'select kind, id from content.items where hidden order by id',
    );
    return {
      'version': version,
      'exercises': exercises,
      'hidden': [
        for (final r in hidden)
          if (r['kind'] == 'exercise') r['id'],
      ],
      'recipes': data(ContentKind.recipe),
      'hidden_recipes': [
        for (final r in hidden)
          if (r['kind'] == 'recipe') r['id'],
      ],
      'videos': [
        for (final f in files)
          {
            'id': f['id'],
            'bytes': f['final_bytes'],
            'source': f['source'],
            'license': f['license'],
          },
      ],
    };
  }

  /// Makes this server plan with the latest published exercises.
  Future<void> refreshLibrary() async {
    final content = await published(known: _loaded);
    if (content == null) return;
    // Something can be written under other rules. What is built in then stays
    // in use, so one bad entry never stops everybody's plans.
    List<T> read<T>(String key, T Function(Object? json) parse) {
      final items = <T>[];
      for (final json in content[key]! as List) {
        try {
          items.add(parse(json));
        } on InvalidRecord {
          continue;
        }
      }
      return items;
    }

    Set<String> ids(String key) =>
        (content[key]! as List).cast<String>().toSet();
    publishExercises(
      read('exercises', exerciseFromJson),
      hidden: ids('hidden'),
    );
    publishRecipes(
      read('recipes', recipeFromJson),
      hidden: ids('hidden_recipes'),
    );
    _loaded = content['version']! as int;
  }

  // The library

  Future<List<Map<String, Object?>>> library(ContentKind kind) => _run((
    tx,
  ) async {
    final rows = {
      for (final r in await _rows(
        tx,
        'select e.id, e.hidden, l.data as live, d.data as draft, '
        "coalesce(l.checked_name, '') <> '' as checked "
        'from content.items e '
        'left join content.versions l '
        'on l.kind = e.kind and l.item_id = e.id and l.version = e.live_version '
        'left join content.versions d '
        'on d.kind = e.kind and d.item_id = e.id and d.published_at is null '
        'where e.kind = @k',
        {'k': kind.name},
      ))
        r['id'] as String: r,
    };
    final items = <Map<String, Object?>>[];
    for (final id in {...kind.builtInIds, ...rows.keys}) {
      final row = rows[id];
      final live = row?['live'] as Map<String, dynamic>? ?? kind.builtIn(id);
      final draft = row?['draft'] as Map<String, dynamic>?;
      final shown = live ?? draft;
      if (shown == null) continue; // A new one whose draft was thrown away.
      items.add({
        'id': id,
        'name': shown['name'] ?? id,
        if (kind == ContentKind.exercise) ...{
          'kind': shown['kind'],
          'level': shown['level'],
          'video': live?['video'] != null || live?['web_video'] != null,
        } else ...{
          'slots': shown['slots'],
          'vegetarian': shown['vegetarian'],
          'vegan': shown['vegan'],
          'calories': (shown['per_serving'] as Map?)?['calories'],
        },
        'live': live != null,
        'draft': draft != null,
        'hidden': row?['hidden'] ?? false,
        'checked': row?['checked'] ?? false,
      });
    }
    return items;
  });

  Future<Map<String, Object?>> item(ContentKind kind, String id) =>
      _run((tx) => _item(tx, kind, id));

  Future<Map<String, Object?>> _item(
    TxSession tx,
    ContentKind kind,
    String id,
  ) async {
    final state = await _rows(
      tx,
      'select live_version, hidden from content.items '
      'where kind = @k and id = @id',
      {'k': kind.name, 'id': id},
    );
    final versions = await _rows(
      tx,
      'select version, data, saved_by, saved_at, checked_name, checked_at, '
      'published_by, published_at from content.versions '
      'where kind = @k and item_id = @id order by version desc',
      {'k': kind.name, 'id': id},
    );
    final builtIn = kind.builtIn(id);
    final draft = versions.where((v) => v['published_at'] == null).firstOrNull;
    final liveVersion = state.firstOrNull?['live_version'] as int? ?? 0;
    final live = _dataOf(versions, liveVersion, builtIn);
    if (live == null && draft == null) {
      throw ApiError(404, 'not_found', 'There is no such ${kind.name}');
    }
    final changes = await _rows(
      tx,
      'select at, who, what from content.changes where item = @id '
      'order by id desc limit 50',
      {'id': kind.item(id)},
    );
    return {
      'id': id,
      'live': live,
      'live_version': liveVersion,
      'draft': draft?['data'],
      'hidden': state.firstOrNull?['hidden'] ?? false,
      'can_hide': _canHide(kind, id),
      'needs_check': draft != null && _needsCheck(kind, live, draft),
      'checked_name': draft?['checked_name'],
      'problems': draft == null
          ? const []
          : await _problems(tx, kind, live, draft),
      'versions': [
        for (final v in versions)
          if (v['published_at'] != null)
            {
              'version': v['version'],
              'published_by': v['published_by'],
              'published_at': _iso(v['published_at']),
              'checked_name': v['checked_name'],
            },
        if (builtIn != null) {'version': 0},
      ],
      'changes': [
        for (final c in changes)
          {'at': _iso(c['at']), 'who': c['who'], 'what': c['what']},
      ],
    };
  }

  /// Plans fall back on some exercises when nothing else fits.
  static bool _canHide(ContentKind kind, String id) =>
      kind != ContentKind.exercise || !essentialExercises.contains(id);

  static String? _iso(Object? time) =>
      time == null ? null : formatInstant(time as DateTime);

  static Map<String, dynamic>? _dataOf(
    List<Map<String, dynamic>> versions,
    int version,
    Map<String, dynamic>? builtIn,
  ) => version == 0
      ? builtIn
      : versions.firstWhere((v) => v['version'] == version)['data']
            as Map<String, dynamic>;

  /// Whether an expert must look before [draft] goes out: the item is new,
  /// or an answer that decides who gets it has changed.
  static bool _needsCheck(
    ContentKind kind,
    Map<String, dynamic>? live,
    Map<String, dynamic> draft,
  ) {
    if (live == null) return true;
    try {
      return kind.safety(live) != kind.safety(draft['data']);
    } on InvalidRecord {
      return true;
    }
  }

  /// What still stands in the way of publishing, in words for the editor.
  Future<List<Map<String, String>>> _problems(
    TxSession tx,
    ContentKind kind,
    Map<String, dynamic>? live,
    Map<String, dynamic> draft,
  ) async {
    final problems = <Map<String, String>>[];
    final Object item;
    try {
      item = switch (kind) {
        ContentKind.exercise => exerciseFromJson(draft['data']),
        ContentKind.recipe => recipeFromJson(draft['data']),
      };
    } on InvalidRecord catch (e) {
      return [
        {'field': e.field, 'problem': e.problem},
      ];
    }
    if (item is Recipe && item.calories <= 0) {
      problems.add({
        'field': 'ingredients',
        'problem': 'are not all in the food data, so match them again',
      });
    }
    if (item is Exercise && item.video != null) {
      final video = (await _rows(
        tx,
        'select status, source, license from content.videos '
        'where id = @id::uuid',
        {'id': item.video},
      )).firstOrNull;
      if (video?['status'] != 'ready') {
        problems.add({'field': 'video', 'problem': 'is not ready yet'});
      } else if (video!['source'] == null || video['license'] == null) {
        problems.add({
          'field': 'video',
          'problem': 'needs its source and license',
        });
      }
    }
    if (_needsCheck(kind, live, draft) && draft['checked_name'] == null) {
      problems.add({'field': 'check', 'problem': kind.checkNeeded});
    }
    return problems;
  }

  Future<Map<String, Object?>> saveDraft(
    Manager who,
    ContentKind kind,
    String id,
    Object? data,
  ) => _run((tx) async {
    if (data is! Map<String, Object?> ||
        data['id'] != id ||
        id.length > 60 ||
        !RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(id) ||
        jsonEncode(data).length > _maxDraftChars) {
      throw const ApiError(400, 'invalid_request', 'This cannot be saved');
    }
    final builtIn = kind == ContentKind.exercise ? builtInExercises[id] : null;
    // The kind and the job decide what a plan is built from, and old plans
    // point at the exercise. A different job is a different exercise.
    if (builtIn != null &&
        (data['kind'] != builtIn.kind.wire ||
            data['slot'] != builtIn.slot.name)) {
      throw const ApiError(
        400,
        'invalid_request',
        'The type and job of a built-in exercise cannot change',
      );
    }
    if (kind == ContentKind.recipe) {
      data['per_serving'] = await _nutrition(tx, data);
    }
    await _lock(tx, kind, id);
    await _rows(
      tx,
      'insert into content.versions '
      '(kind, item_id, version, data, saved_by, saved_at) '
      'select @k, @id, coalesce(max(version), 0) + 1, @data::jsonb, @who, @t::timestamptz '
      'from content.versions where kind = @k and item_id = @id '
      // A change after the expert looked needs a new look.
      'on conflict (kind, item_id) where published_at is null do update set '
      'data = excluded.data, saved_by = excluded.saved_by, '
      'saved_at = excluded.saved_at, checked_name = null, checked_by = null, '
      'checked_at = null',
      {
        'k': kind.name,
        'id': id,
        'data': jsonEncode(data),
        'who': who.email,
        't': _time,
      },
    );
    await _note(tx, who, 'saved a draft', kind.item(id));
    return _item(tx, kind, id);
  });

  /// Always worked out here, so that nobody types in nutrition by hand. Empty
  /// until the recipe is complete.
  Future<Amounts> _nutrition(TxSession tx, Object? data) async {
    final Recipe recipe;
    try {
      recipe = recipeFromJson(data);
    } on InvalidRecord {
      return const {};
    }
    final ids = {for (final i in recipe.ingredients) i.food!};
    final rows = await _rows(
      tx,
      'select id, amounts::float8[] as amounts from food.foods '
      'where id = any(@ids)',
      {'ids': TypedValue(Type.bigIntegerArray, ids.toList())},
    );
    if (rows.length < ids.length) return const {};
    return nutritionOf(recipe, {
      for (final r in rows) r['id'] as int: storedAmounts(r['amounts'] as List),
    });
  }

  Future<Map<String, Object?>> discardDraft(
    Manager who,
    ContentKind kind,
    String id,
  ) => _run((tx) async {
    await _lock(tx, kind, id);
    await _rows(
      tx,
      'delete from content.versions where kind = @k and item_id = @id and published_at is null',
      {'k': kind.name, 'id': id},
    );
    await _note(tx, who, 'threw the draft away', kind.item(id));
    return {'id': id};
  });

  /// Records the trainer or dietitian who confirmed the draft's answers.
  Future<Map<String, Object?>> check(
    Manager who,
    ContentKind kind,
    String id,
    String name,
  ) => _run((tx) async {
    final clean = name.trim();
    if (clean.isEmpty || clean.length > 80) {
      throw const ApiError(400, 'invalid_request', 'Enter your name');
    }
    await _lock(tx, kind, id);
    final draft = await _draft(tx, kind, id);
    try {
      kind.safety(draft['data']);
    } on InvalidRecord catch (e) {
      throw ApiError(409, 'unfinished', e.message);
    }
    await _rows(
      tx,
      'update content.versions set checked_name = @n, checked_by = @who, '
      'checked_at = @t::timestamptz '
      'where kind = @k and item_id = @id and published_at is null',
      {'k': kind.name, 'id': id, 'n': clean, 'who': who.email, 't': _time},
    );
    await _note(
      tx,
      who,
      'confirmed the safety answers as $clean',
      kind.item(id),
    );
    return _item(tx, kind, id);
  });

  Future<Map<String, Object?>> publish(
    Manager who,
    ContentKind kind,
    String id,
  ) => _run((tx) async {
    await _lock(tx, kind, id);
    final now = await _item(tx, kind, id);
    if (now['draft'] == null) {
      throw const ApiError(409, 'no_draft', 'There is nothing to publish');
    }
    final problems = (now['problems']! as List).cast<Map<String, String>>();
    if (problems.isNotEmpty) {
      throw ApiError(
        409,
        'unfinished',
        '${problems.first['field']}: ${problems.first['problem']}',
      );
    }
    await _rows(
      tx,
      'with done as (update content.versions set published_by = @who, '
      'published_at = @t::timestamptz where kind = @k and item_id = @id '
      'and published_at is null returning version) '
      'update content.items set live_version = (select version from done) '
      'where kind = @k and id = @id',
      {'k': kind.name, 'id': id, 'who': who.email, 't': _time},
    );
    await _changed(tx);
    await _note(tx, who, 'published', kind.item(id));
    return _item(tx, kind, id);
  });

  /// Goes back to a version that was live before. 0 is the built-in one.
  Future<Map<String, Object?>> restore(
    Manager who,
    ContentKind kind,
    String id,
    int version,
  ) => _run((tx) async {
    await _lock(tx, kind, id);
    final found = version == 0
        ? kind.builtInIds.contains(id)
        : (await _rows(
            tx,
            'select 1 from content.versions where kind = @k and item_id = @id '
            'and version = @v and published_at is not null',
            {'k': kind.name, 'id': id, 'v': version},
          )).isNotEmpty;
    if (!found) {
      throw const ApiError(404, 'not_found', 'There is no such version');
    }
    await _rows(
      tx,
      'update content.items set live_version = @v '
      'where kind = @k and id = @id',
      {'k': kind.name, 'id': id, 'v': version},
    );
    await _changed(tx);
    await _note(
      tx,
      who,
      version == 0
          ? 'went back to the built-in version'
          : 'went back to version $version',
      kind.item(id),
    );
    return _item(tx, kind, id);
  });

  Future<Map<String, Object?>> setHidden(
    Manager who,
    ContentKind kind,
    String id,
    bool hidden,
  ) => _run((tx) async {
    if (!_canHide(kind, id)) {
      throw const ApiError(
        409,
        'essential',
        'Plans need this exercise, so it cannot be hidden',
      );
    }
    // Throws when there is no such exercise.
    await _item(tx, kind, id);
    await _lock(tx, kind, id);
    await _rows(
      tx,
      'update content.items set hidden = @h '
      'where kind = @k and id = @id',
      {'k': kind.name, 'id': id, 'h': hidden},
    );
    await _changed(tx);
    await _note(tx, who, hidden ? 'hid' : 'showed again', kind.item(id));
    return _item(tx, kind, id);
  });

  // Videos

  Future<Map<String, Object?>> video(String id) => _run((tx) => _video(tx, id));

  Future<Map<String, Object?>> _video(TxSession tx, String id) async {
    if (!isUuid(id)) {
      throw const ApiError(404, 'not_found', 'There is no such video');
    }
    final rows = await _rows(
      tx,
      'select id::text, file_name, bytes, status, problem, final_bytes, '
      'has_cover, source, license from content.videos where id = @id::uuid',
      {'id': id},
    );
    if (rows.isEmpty) {
      throw const ApiError(404, 'not_found', 'There is no such video');
    }
    return rows.single;
  }

  Future<String> addVideo(Manager who, String name, int bytes) =>
      _run((tx) async {
        final id = newId();
        await _rows(
          tx,
          'insert into content.videos (id, file_name, bytes, status, added_by, added_at) '
          "values (@id::uuid, @n, @b, 'uploading', @who, @t::timestamptz)",
          {'id': id, 'n': name, 'b': bytes, 'who': who.email, 't': _time},
        );
        await _note(tx, who, 'started uploading $name', id);
        return id;
      });

  Future<void> videoStatus(
    String id,
    String status, {
    String? problem,
    int? finalBytes,
    bool cover = false,
  }) => _run(
    (tx) => _rows(
      tx,
      'update content.videos set status = @s, problem = @p, '
      'final_bytes = @b, has_cover = @c where id = @id::uuid',
      {'id': id, 's': status, 'p': problem, 'b': finalBytes, 'c': cover},
    ),
  );

  Future<Map<String, Object?>> videoCredit(
    Manager who,
    String id, {
    required String? source,
    required String? license,
  }) => _run((tx) async {
    String? clean(String? text) {
      final value = text?.trim() ?? '';
      if (value.length > 500) {
        throw const ApiError(400, 'invalid_request', 'That is too long');
      }
      return value.isEmpty ? null : value;
    }

    await _video(tx, id);
    await _rows(
      tx,
      'update content.videos set source = @s, license = @l where id = @id::uuid',
      {'id': id, 's': clean(source), 'l': clean(license)},
    );
    // Apps show the credit, so they need to hear about it.
    await _changed(tx);
    await _note(tx, who, 'changed the source or license', id);
    return _video(tx, id);
  });

  Future<List<String>> unfinishedVideos() => _run(
    (tx) async => [
      for (final r in await _rows(
        tx,
        "select id::text from content.videos where status = 'processing'",
      ))
        r['id'] as String,
    ],
  );

  // Shared steps

  /// Makes two people working on the same item take turns.
  Future<void> _lock(TxSession tx, ContentKind kind, String id) async {
    await _rows(
      tx,
      'insert into content.items (kind, id) values (@k, @id) '
      'on conflict do nothing',
      {'k': kind.name, 'id': id},
    );
    await _rows(
      tx,
      'select 1 from content.items where kind = @k and id = @id for update',
      {'k': kind.name, 'id': id},
    );
  }

  Future<Map<String, dynamic>> _draft(
    TxSession tx,
    ContentKind kind,
    String id,
  ) async {
    final rows = await _rows(
      tx,
      'select data, checked_name from content.versions '
      'where kind = @k and item_id = @id and published_at is null',
      {'k': kind.name, 'id': id},
    );
    return rows.firstOrNull ??
        (throw const ApiError(409, 'no_draft', 'There is no draft'));
  }

  Future<void> _changed(TxSession tx) =>
      _rows(tx, 'update content.state set version = version + 1');

  Future<void> _note(TxSession tx, Manager who, String what, String item) =>
      _rows(
        tx,
        'insert into content.changes (at, who, what, item) '
        'values (@t::timestamptz, @who, @what, @item)',
        {'t': _time, 'who': who.email, 'what': what, 'item': item},
      );
}
