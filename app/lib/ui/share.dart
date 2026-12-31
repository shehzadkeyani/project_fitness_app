import 'dart:async';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database.dart';
import '../logic/share.dart';
import 'account_data.dart';
import 'labels.dart';
import 'send_file.dart';
import 'share_picture.dart';
import 'widgets.dart';

/// Ways out of the app. Tests put their own in.
class ShareWays {
  const ShareWays();

  /// Opens the device's share menu.
  Future<void> send(String name, Uint8List picture, String? text, Rect? from) =>
      sendFile(name, picture, mimeType: 'image/png', text: text, from: from);

  /// False when the person changed their mind.
  Future<bool> save(String name, Uint8List picture) => saveFile(
    name,
    picture,
    const XTypeGroup(label: 'PNG', extensions: ['png']),
  );

  Future<bool> open(Uri page) =>
      launchUrl(page, mode: LaunchMode.externalApplication);
}

/// Sites that take a text by link. None of them takes a picture that way.
Map<String, Uri> textLinks(ShareCard card) => {
  'WhatsApp': Uri.https('wa.me', '/', {'text': card.text}),
  // X counts some characters twice, so this stays under its 280.
  'X': Uri.https('x.com', '/intent/post', {'text': card.textWithin(250)}),
};

String _firstName(AccountData data) =>
    data.profile?.name.split(' ').first ?? '';

Route<void> _page(Shareable what) =>
    MaterialPageRoute<void>(builder: (_) => SharePage(what: what));

Shareable workoutToShare(
  AccountData data,
  WorkoutLog workout,
  List<WorkoutSet> sets,
) => shareWorkout(
  workout,
  sets,
  date: showDate(workout.performedOn),
  firstName: _firstName(data),
  units: data.units,
);

Future<void> openShareWorkout(BuildContext context, WorkoutLog workout) async {
  final data = AccountScope.of(context);
  final navigator = Navigator.of(context);
  final sets = await data.store.setsOf(workout.id);
  await navigator.push(_page(workoutToShare(data, workout, sets)));
}

void openShare(BuildContext context, Shareable what) =>
    unawaited(Navigator.of(context).push(_page(what)));

Shareable progressToShare(
  AccountData data, {
  required int done,
  required int planned,
}) {
  final today = formatDate(data.store.now());
  return shareProgress(
    goal: goalLabels[data.goal?.type],
    targets: data.targets,
    measurements: data.measurements,
    done: done,
    planned: planned,
    day: today,
    date: showDate(today),
    firstName: _firstName(data),
    units: data.units,
  );
}

Shareable weekToShare(AccountData data, List<PlanSession> sessions) =>
    shareWeek(sessions, data.items, firstName: _firstName(data));

Shareable ownPlanToShare(AccountData data, CustomPlan plan, double? calories) =>
    shareOwnPlan(
      plan,
      data.workoutsOf(plan.id),
      data.customExercises,
      calories: calories,
      firstName: _firstName(data),
    );

/// Shows exactly what goes out, lets the person leave things out, and only
/// then hands it to another app.
class SharePage extends StatefulWidget {
  const SharePage({
    super.key,
    required this.what,
    this.ways = const ShareWays(),
  });
  final Shareable what;
  final ShareWays ways;
  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  final _picture = GlobalKey();
  late Set<String> _chosen = {
    for (final o in widget.what.options)
      if (o.on) o.key,
  };
  bool _withText = true;
  bool _busy = false;

  Future<Uint8List> _draw() async {
    await precacheImage(shareIcon, context);
    // The last choice may not be drawn yet.
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: sharePictureScale);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _try(Future<String?> Function() work, String problem) async {
    setState(() => _busy = true);
    String? notice;
    try {
      notice = await work();
    } catch (_) {
      // Every system fails in its own way, some with errors that are no
      // exceptions.
      notice = problem;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (notice != null) showNotice(context, notice);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final ways = widget.ways;
    final card = widget.what.make(_chosen);
    final name = 'fit-persona-${widget.what.fileName}.png';

    final preview = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sharePictureSize.width),
        child: Semantics(
          label: 'Picture to share: ${card.text}',
          image: true,
          child: ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FittedBox(
                child: RepaintBoundary(
                  key: _picture,
                  child: SharePicture(card: card),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final share = Builder(
      builder: (button) => FilledButton.icon(
        onPressed: _busy
            ? null
            : () => _try(
                () async {
                  final from = placeOf(button);
                  final picture = await _draw();
                  await ways.send(
                    name,
                    picture,
                    _withText ? card.text : null,
                    from,
                  );
                  return null;
                },
                kIsWeb
                    ? 'This browser cannot share pictures. Save the picture instead.'
                    : 'The share menu could not be opened.',
              ),
        icon: const Icon(Icons.share),
        label: const Text('Share'),
      ),
    );

    final choices = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        MultiChoiceField(
          title: 'What to show',
          options: {for (final o in widget.what.options) o.key: o.label},
          values: _chosen,
          onChanged: (v) => setState(() => _chosen = v),
        ),
        Panel(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Send this text with the picture'),
                value: _withText,
                onChanged: (v) => setState(() => _withText = v),
              ),
              if (_withText)
                Text(
                  card.text,
                  key: const Key('share-text'),
                  style: theme.textTheme.bodyMedium,
                ),
            ],
          ),
        ),
        Text(
          'Only what you see here is shared. The app you pick decides who can see it after that. Some apps take the '
          'picture without the text.',
          style: theme.textTheme.bodySmall,
        ),
        if (wide) share,
        if (!isPhone) ...[
          FilledButton.tonalIcon(
            onPressed: _busy
                ? null
                : () => _try(() async {
                    final saved = await ways.save(name, await _draw());
                    return saved ? 'The picture was saved.' : null;
                  }, 'The picture could not be saved. Try another place.'),
            icon: const Icon(Icons.download),
            label: const Text('Save picture'),
          ),
          Text(
            'For Instagram, Facebook or TikTok, save the picture and add it to a post on their website. '
            'Or send only the text:',
            style: theme.textTheme.bodySmall,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final MapEntry(key: site, value: link) in textLinks(
                card,
              ).entries)
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _try(
                          () async => await ways.open(link)
                              ? null
                              : '$site could not be opened.',
                          '$site could not be opened.',
                        ),
                  icon: const Icon(Icons.open_in_new),
                  label: Text('Text on $site'),
                ),
            ],
          ),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Share')),
      // In reach, however long the text is.
      bottomNavigationBar: wide
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: share,
              ),
            ),
      body: PageBody(
        maxWidth: 900,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                SizedBox(width: sharePictureSize.width, child: preview),
                Expanded(child: choices),
              ],
            )
          else ...[
            preview,
            choices,
          ],
        ],
      ),
    );
  }
}
