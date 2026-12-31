import 'package:flutter/widgets.dart';

import '../reminders/notifier.dart';

Never _notHere() => throw UnsupportedError('Only in a browser');

bool get isSafeAddress => _notHere();

Future<void> takeOver(Future<void> Function() onLost) => _notHere();

Notifier tabNotifier() => _notHere();

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.page});
  final Uri page;
  @override
  Widget build(BuildContext context) => _notHere();
}

void pausePlayer() => _notHere();
