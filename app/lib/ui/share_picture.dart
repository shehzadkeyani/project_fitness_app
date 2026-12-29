import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../logic/share.dart';

/// Tall, the largest shape that feeds show whole.
const sharePictureSize = Size(360, 450);

/// Three times [sharePictureSize], so 1080 by 1350 pixels.
const sharePictureScale = 3.0;

const shareIcon = AssetImage('assets/brand/icon.png');

const _back = Color(0xFF185A4B);
const _pale = Color(0xFFA9D9C5);
const _bright = Color(0xFFFF8045);

/// The picture that is shared. It looks the same on every device, whatever the
/// colors and text size of the app.
class SharePicture extends StatelessWidget {
  const SharePicture({super.key, required this.card});
  final ShareCard card;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: SizedBox.fromSize(
      size: sharePictureSize,
      child: Material(
        color: _back,
        textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: Colors.white,
          fontSize: 15,
          height: 1.3,
          letterSpacing: 0,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (card.above != null)
                Text(
                  card.above!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _pale, fontSize: 14),
                ),
              Text(
                card.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (card.stats.isNotEmpty) ...[
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 28,
                    children: [
                      for (final s in card.stats)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.value,
                              style: const TextStyle(
                                color: _bright,
                                fontSize: 32,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              s.label,
                              style: const TextStyle(
                                color: _pale,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Expanded(child: _Lines(lines: card.lines)),
              const SizedBox(height: 16),
              Row(
                spacing: 10,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: const Image(image: shareIcon, width: 28, height: 28),
                  ),
                  const Text(
                    appName,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// As many lines as there is room for, and how many are missing.
class _Lines extends StatelessWidget {
  const _Lines({required this.lines});
  final List<ShareLine> lines;

  static double _heightOf(ShareLine l) =>
      28 + (l.note == null ? 0 : 19) + (l.progress == null ? 0 : 14);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      const last = 24.0;
      final total = lines.fold(0.0, (sum, l) => sum + _heightOf(l));
      var shown = lines.length;
      if (total > space.maxHeight) {
        var used = last;
        shown = 0;
        while (used + _heightOf(lines[shown]) <= space.maxHeight) {
          used += _heightOf(lines[shown++]);
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines.take(shown))
            SizedBox(
              height: _heightOf(l),
              child: _Line(line: l),
            ),
          if (shown < lines.length)
            SizedBox(
              height: last,
              child: Text(
                'and ${lines.length - shown} more',
                style: const TextStyle(color: _pale),
              ),
            ),
        ],
      );
    },
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.line});
  final ShareLine line;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              line.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (line.detail != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: Text(
                line.detail!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _pale),
              ),
            ),
        ],
      ),
      if (line.note != null)
        Text(
          line.note!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _pale, fontSize: 13),
        ),
      if (line.progress != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: LinearProgressIndicator(
            value: line.progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: _bright,
            backgroundColor: Colors.white24,
          ),
        ),
    ],
  );
}
