import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/logic/share.dart';
import 'package:fitness_app/ui/share.dart';
import 'package:fitness_app/ui/share_picture.dart';
import 'package:fitness_app/ui/theme.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _at = '2026-12-28T18:00:00Z';

WorkoutLog _workout() => WorkoutLog(
  id: 'w',
  editedAt: _at,
  rev: 1,
  kind: 'strength',
  title: 'Upper body',
  performedOn: '2026-12-28',
  startedAt: '2026-12-28T18:00:00Z',
  endedAt: '2026-12-28T18:42:00Z',
  rating: 'hard',
);

WorkoutSet _set(String exercise, int no, {double? kg, int? reps, int? sec}) =>
    WorkoutSet(
      id: '$exercise$no',
      editedAt: _at,
      rev: 1,
      workoutLogId: 'w',
      exerciseId: exercise,
      setNo: no,
      weightKg: kg,
      reps: reps,
      seconds: sec,
      doneAt: '2026-12-28T18:0$no:00Z',
    );

Exercise _in(Slot slot) =>
    exerciseLibrary.values.firstWhere((e) => e.slot == slot);

Shareable _shareWorkout() => shareWorkout(
  _workout(),
  [
    _set(_in(Slot.raise).id, 1, sec: 60),
    _set('bench-press', 1, kg: lbToKg(95), reps: 10),
    _set('bench-press', 2, kg: lbToKg(100), reps: 8),
    _set('plank', 1, sec: 45),
  ],
  date: 'Dec 28, 2026',
  firstName: 'Sam',
  units: UnitSystem.us,
);

Target _target(String kind, double start, double target) => Target(
  id: kind,
  editedAt: _at,
  rev: 1,
  kind: kind,
  startValue: start,
  targetValue: target,
  setAt: '2026-12-01T00:00:00Z',
);

Shareable _shareProgress() => shareProgress(
  goal: 'Lose fat',
  targets: {
    (kind: MeasurementKind.weight, label: null): _target(
      'weight',
      lbToKg(192),
      lbToKg(172),
    ),
  },
  measurements: [
    Measurement(
      id: 'm',
      editedAt: _at,
      rev: 1,
      kind: 'weight',
      value: lbToKg(183),
      measuredOn: '2026-12-28',
      measuredAt: '2026-12-28T08:00:00Z',
    ),
  ],
  done: 3,
  planned: 5,
  day: '2026-12-28',
  date: 'Dec 28, 2026',
  firstName: 'Sam',
  units: UnitSystem.us,
);

Set<String> _usual(Shareable s) => {
  for (final o in s.options)
    if (o.on) o.key,
};
Set<String> _all(Shareable s) => {for (final o in s.options) o.key};

class _Ways extends ShareWays {
  final sent = <({String name, Uint8List picture, String? text})>[];
  final saved = <String>[];
  final opened = <Uri>[];
  bool broken = false;

  @override
  Future<void> send(
    String name,
    Uint8List picture,
    String? text,
    Rect? from,
  ) async {
    if (broken) throw UnimplementedError();
    sent.add((name: name, picture: picture, text: text));
  }

  @override
  Future<bool> save(String name, Uint8List picture) async {
    saved.add(name);
    return true;
  }

  @override
  Future<bool> open(Uri page) async {
    opened.add(page);
    return true;
  }
}

void main() {
  test('a workout leaves out weights, the name and how it felt', () {
    final what = _shareWorkout();
    final usual = what.make(_usual(what)).text;
    expect(usual, contains('Upper body, Dec 28, 2026'));
    expect(usual, contains('42 min, 2 exercises, 3 sets'));
    expect(usual, contains('${exerciseLibrary['bench-press']!.name}: 2 sets'));
    expect(usual, contains('45 sec'));
    expect(usual, isNot(contains(_in(Slot.raise).name)));
    expect(usual, isNot(contains('lb')));
    expect(usual, isNot(contains('Sam')));

    final all = what.make(_all(what)).text;
    expect(all, contains('2 sets, 100 lb × 8'));
    expect(all, contains('Sam'));
    expect(all, isNot(contains('hard')));

    final none = what.make(const {});
    expect(none.lines, isEmpty);
    expect(none.stats, isEmpty);
    expect(none.above, isNull);
  });

  test('progress shows body numbers only when they are chosen', () {
    final what = _shareProgress();
    final usual = what.make(_usual(what)).text;
    expect(usual, contains('Weight: 45%'));
    expect(usual, contains('3 of 5 workouts this week'));
    for (final number in ['192', '183', '172']) {
      expect(usual, isNot(contains(number)));
    }
    final all = what.make(_all(what)).text;
    expect(all, contains('192 lb to 183 lb, target 172 lb'));
    final less = what.make(_all(what).difference({'target-0', 'goal'})).text;
    expect(less, isNot(contains('Weight')));
    expect(less, isNot(contains('Lose fat')));
  });

  test('long texts are cut at a whole line', () {
    final card = ShareCard(
      title: 'My plan',
      lines: [
        for (var i = 0; i < 30; i++) ShareLine('Workout $i', detail: '45 min'),
      ],
    );
    final short = card.textWithin(250);
    expect(short.length, lessThanOrEqualTo(250));
    expect(short, endsWith('Fit Persona'));
    expect(
      short.split('\n').where((l) => l.startsWith('Workout')),
      everyElement(endsWith('45 min')),
    );
    expect(textLinks(card)['X']!.queryParameters['text'], short);
  });

  Future<_Ways> show(WidgetTester tester, Shareable what, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ways = _Ways();
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: SharePage(what: what, ways: ways),
      ),
    );
    return ways;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    // The page is called Share too.
    final target = label == 'Share'
        ? find.widgetWithText(FilledButton, label)
        : find.text(label).first;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a phone sends the picture and the text on the screen', (
    tester,
  ) async {
    final ways = await show(tester, _shareWorkout(), const Size(390, 844));
    expect(find.text('Save picture'), findsNothing);
    await tap(tester, 'Exercises');
    await tap(tester, 'Share');
    final (:name, :picture, :text) = ways.sent.single;
    expect(name, 'fit-persona-workout-2026-12-28.png');
    expect(text, isNot(contains('sets')));
    final size = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(picture);
      final image = (await codec.getNextFrame()).image;
      return (image.width, image.height);
    });
    expect(size, (1080, 1350));

    await tap(tester, 'Send this text with the picture');
    expect(find.byKey(const Key('share-text')), findsNothing);
    await tap(tester, 'Share');
    expect(ways.sent.last.text, isNull);

    ways.broken = true;
    await tap(tester, 'Share');
    expect(find.text('The share menu could not be opened.'), findsOneWidget);
  });

  testWidgets('a computer can also save the picture or open a site', (
    tester,
  ) async {
    final ways = await show(tester, _shareProgress(), const Size(1280, 800));
    await tap(tester, 'Save picture');
    expect(ways.saved, ['fit-persona-progress-2026-12-28.png']);
    expect(find.text('The picture was saved.'), findsOneWidget);
    await tap(tester, 'Text on WhatsApp');
    expect(ways.opened.single.host, 'wa.me');
    expect(ways.opened.single.queryParameters['text'], contains('Weight: 45%'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('the picture has room for long names and many lines', (
    tester,
  ) async {
    for (final notes in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SharePicture(
              card: ShareCard(
                title: 'A very long name for a plan ' * 3,
                above: 'Sam, Dec 28, 2026 ' * 4,
                stats: [
                  for (var i = 0; i < 3; i++)
                    (value: '12,345', label: 'workouts this week'),
                ],
                lines: [
                  for (var i = 0; i < 20; i++)
                    ShareLine(
                      'Bulgarian split squat with a long name $i',
                      detail: '3 sets, 1,000 lb each × 12',
                      note: notes ? 'Mon, Tue, Wed, Thu, Fri and Sat' : null,
                      progress: notes ? 0.5 : null,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining(RegExp(r'^and \d+ more$')), findsOneWidget);
    }
  });

  test('the icon in the picture is in the app', () {
    expect(File(shareIcon.assetName).existsSync(), isTrue);
  });
}
