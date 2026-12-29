import 'dart:io';

import 'package:fitness_app/ui/exercise_picture.dart';
import 'package:fitness_app/ui/watch_video.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a video that cannot play leaves the drawing', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ExerciseVideo(
          file: File('/nowhere.mp4'),
          height: 100,
          playing: true,
          otherwise: const Text('drawing'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('drawing'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a web video that is only a link says where it goes', (
    tester,
  ) async {
    final plain = exerciseToJson(builtInExercises['bench-press']!);
    Future<void> show(Map<String, Object?>? web) => tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: WatchButton(
            exercise: exerciseFromJson({...plain, 'web_video': web}),
          ),
        ),
      ),
    );
    await show({'url': 'https://www.instagram.com/reel/a/', 'embed': false});
    expect(find.text('Opens instagram.com. Needs internet.'), findsOneWidget);
    // Without a web view on the device, an embedded video opens outside too.
    await show({'url': 'https://youtu.be/dQw4w9WgXcQ', 'embed': true});
    expect(find.text('Opens YouTube. Needs internet.'), findsOneWidget);
    await show(null);
    expect(find.text('Watch video'), findsNothing);
  });

  test('links in the player open outside the app', () {
    final page = Uri.parse('https://api.test/watch/youtube/dQw4w9WgXcQ?play=1');
    bool stays(String url, bool mainFrame, TargetPlatform platform) =>
        staysInPlayer(
          url,
          page: page,
          mainFrame: mainFrame,
          platform: platform,
        );
    const embed = 'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ';
    const channel = 'https://www.youtube.com/@coach';
    for (final platform in TargetPlatform.values) {
      expect(stays('$page', true, platform), isTrue);
      expect(stays(channel, true, platform), isFalse);
    }
    expect(stays(embed, false, TargetPlatform.iOS), isTrue);
    // A new window, which Windows reports this way.
    expect(stays(channel, false, TargetPlatform.windows), isFalse);
  });
}
