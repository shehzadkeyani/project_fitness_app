import 'dart:io';

import 'package:fitness_app/ui/exercise_picture.dart';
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
}
