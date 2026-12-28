import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets.dart';

const _folder = 'assets/exercises';

/// The movement, drawn in three poses. It stays still for people who turned
/// animations off, and in lists.
class ExercisePicture extends StatefulWidget {
  const ExercisePicture({
    super.key,
    required this.exercise,
    required this.size,
    this.moving = true,
  });
  final Exercise? exercise;
  final double size;
  final bool moving;

  @override
  State<ExercisePicture> createState() => _ExercisePictureState();
}

class _ExercisePictureState extends State<ExercisePicture> {
  static const _poses = [1, 2, 3, 2];
  Timer? _timer;
  int _at = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(ExercisePicture old) {
    super.didUpdateWidget(old);
    if (old.exercise?.id != widget.exercise?.id) {
      _at = 0;
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    _timer = null;
    final still = MediaQuery.disableAnimationsOf(context);
    if (!widget.moving || still || widget.exercise?.picture == null) return;
    _timer = Timer.periodic(
      const Duration(milliseconds: 800),
      (_) => setState(() => _at = (_at + 1) % _poses.length),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final picture = widget.exercise?.picture;
    final pose = _poses[_at];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: picture == null
            ? Icon(
                kindIcon(widget.exercise?.kind),
                size: widget.size * (widget.size > 100 ? 0.4 : 0.6),
                color: scheme.primary,
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  // All poses stay loaded, so changing never flickers.
                  for (final i in widget.moving ? const [1, 2, 3] : const [1])
                    Opacity(
                      opacity: i == pose || !widget.moving ? 1 : 0,
                      child: Image.asset(
                        '$_folder/$picture-$i.webp',
                        color: scheme.onSurface,
                        cacheWidth: widget.moving ? null : 160,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

IconData kindIcon(TrainingKind? kind) => switch (kind) {
  TrainingKind.strength => Icons.fitness_center,
  TrainingKind.cardio => Icons.directions_run,
  TrainingKind.yoga => Icons.self_improvement,
  TrainingKind.taiChi => Icons.sports_martial_arts,
  TrainingKind.pilates => Icons.accessibility_new,
  TrainingKind.mobility => Icons.accessibility,
  null => Icons.help_outline,
};

/// The credit that the license of the pictures asks for.
class PictureCredits extends StatefulWidget {
  const PictureCredits({super.key});
  @override
  State<PictureCredits> createState() => _PictureCreditsState();
}

class _PictureCreditsState extends State<PictureCredits> {
  late final _adapted = rootBundle
      .loadString('$_folder/CREDITS.md')
      .then(
        (text) => [
          for (final m in RegExp(
            r'^\| ([a-z0-9-]+) \| (https://\S+) \|$',
            multiLine: true,
          ).allMatches(text))
            '${m[1]}: ${m[2]}',
        ],
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Picture credits')),
      body: PageBody(
        children: [
          const SelectableText(
            'Exercise pictures: Workout Guide by Bryl Lim\n'
            'https://github.com/bryllim/workout-guide',
          ),
          const SelectableText(
            'License: Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0)\n'
            'https://creativecommons.org/licenses/by-sa/4.0/',
          ),
          const Text(
            'We made the pictures smaller and show them in the colors of the app. '
            'You may reuse them under the same license.',
          ),
          Text(
            'First pose adapted from Everkinetic',
            style: theme.textTheme.titleMedium,
          ),
          FutureBuilder(
            future: _adapted,
            builder: (context, list) => SelectableText(
              (list.data ?? const []).join('\n'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
