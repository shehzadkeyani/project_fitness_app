import 'dart:async';
import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'account_data.dart';
import 'widgets.dart';

const _folder = 'assets/exercises';

/// The movement: its video once that is on the device, or else a drawing in
/// three poses. It stays still for people who turned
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
    final video = widget.moving
        ? AccountScope.of(context).account.content.videoOf(widget.exercise)
        : null;
    final still = MediaQuery.disableAnimationsOf(context);
    final drawing = SizedBox.square(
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
    );
    return ExcludeSemantics(
      child: video == null
          ? drawing
          : ExerciseVideo(
              key: ValueKey(video),
              video: video,
              height: widget.size,
              playing: !still,
              otherwise: drawing,
            ),
    );
  }
}

/// Plays [video] without sound, over and over. Shows [otherwise] until it is
/// ready, or when this device cannot play it.
class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({
    super.key,
    required this.video,
    required this.height,
    required this.playing,
    required this.otherwise,
  });
  final Uri video;
  final double height;
  final bool playing;
  final Widget otherwise;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  // People train with their own music on.
  static final _options = VideoPlayerOptions(mixWithOthers: true);
  late final _player = kIsWeb
      ? VideoPlayerController.networkUrl(
          widget.video,
          videoPlayerOptions: _options,
        )
      : VideoPlayerController.file(
          File.fromUri(widget.video),
          videoPlayerOptions: _options,
        );
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await _player.initialize();
      await _player.setVolume(0);
      await _player.setLooping(true);
      if (!mounted) return;
      if (widget.playing) await _player.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // The drawing stays.
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose().catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !_ready
      ? widget.otherwise
      : SizedBox(
          height: widget.height,
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: _player.value.aspectRatio,
                child: VideoPlayer(_player),
              ),
            ),
          ),
        );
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
    final videos = AccountScope.of(context).account.content.credits;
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
          if (videos.isNotEmpty) ...[
            Text('Videos', style: theme.textTheme.titleMedium),
            SelectableText(videos.join('\n')),
          ],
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
