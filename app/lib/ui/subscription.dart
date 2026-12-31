import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../billing/shop.dart';
import '../data/database.dart';
import '../sync/sync_api.dart';
import 'account_data.dart';
import 'labels.dart';
import 'plan.dart';
import 'widgets.dart';

void openSubscription(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()));

/// Shown where a paid part is closed.
class ClosedNotice extends StatelessWidget {
  const ClosedNotice({super.key, required this.title, required this.text});
  final String title;

  /// What can still be done.
  final String text;

  @override
  Widget build(BuildContext context) => NoticePanel(
    title: title,
    text: '${AccountScope.of(context).closedBecause} $text',
    action: 'See subscription',
    onAction: () => openSubscription(context),
  );
}

/// One line about the subscription, for the Profile list.
String subscriptionSummary(AccountData data) {
  final e = data.entitlement;
  if (e == null) return 'Not known yet';
  if (data.isSubscribed) return _until(data, e);
  final days = data.freeDaysLeft;
  if (days != null && days > 0) {
    return 'Free month, $days ${days == 1 ? 'day' : 'days'} left';
  }
  return data.closedBecause;
}

String _until(AccountData data, Entitlement e) {
  final day = e.renewsAt == null
      ? null
      : showDate(data.store.dayOf(e.renewsAt!));
  if (e.status == 'grace') return 'Your last payment did not go through';
  if (day == null) return 'Subscribed';
  return e.willRenew == 0 ? 'Cancelled, open until $day' : 'Renews on $day';
}

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Future<Map<Period, Price>?>? _prices;
  Period _period = Period.year;
  bool _busy = false;

  /// Something was bought and the server may not know yet.
  String? _waiting;
  bool _wentToManage = false;
  Timer? _timer;
  int _checks = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the browser is the moment to look.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_waiting != null || _wentToManage) unawaited(_check());
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final data = AccountScope.of(context);
    _prices ??= data.account.shop.prices();
    if (_waiting != null && data.isSubscribed) {
      _timer?.cancel();
      _waiting = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showNotice(context, 'You are subscribed. Thank you!');
        // The weeks that could not be planned are planned now.
        unawaited(data.account.plans.retry());
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Has the server ask the store, then reads the answer. False when there is
  /// no connection.
  Future<bool> _check() async {
    final account = AccountScope.of(context).account;
    try {
      await account.api.refreshEntitlement();
      await account.sync.syncNow();
      return true;
    } on SyncFailure {
      return false;
    }
  }

  void _waitFor(String text) {
    setState(() => _waiting = text);
    _checks = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // After 10 minutes the regular sync is enough.
      if (++_checks > 60) return timer.cancel();
      unawaited(_check());
    });
  }

  Future<void> _run(Future<void> Function() work) async {
    setState(() => _busy = true);
    try {
      await work();
    } on ShopProblem catch (e) {
      if (mounted) showNotice(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _buy(Shop shop) => _run(() async {
    final result = await shop.buy(_period);
    if (!mounted) return;
    switch (result) {
      case Purchase.done:
        _waitFor('Opening your subscription. This takes a few seconds.');
        await _check();
      case Purchase.inBrowser:
        _waitFor(
          kIsWeb
              ? 'Finish paying in the other tab. This page updates by itself.'
              : 'Finish paying in your browser. This page updates by itself.',
        );
      case Purchase.waiting:
        _waitFor(
          'Your payment is waiting for approval. Everything opens when it goes through.',
        );
      case Purchase.cancelled:
        break;
    }
  });

  Future<void> _lookAgain(Shop shop) => _run(() async {
    await shop.restore?.call();
    if (!mounted) return;
    final reached = await _check();
    if (!mounted || AccountScope.of(context).isSubscribed) return;
    showNotice(
      context,
      reached
          ? 'We found no open subscription for this account.'
          : 'Connect to the internet and try again.',
    );
  });

  Future<void> _manage(AccountData data) => _run(() async {
    Uri? page;
    try {
      page = switch (data.entitlement?.source) {
        'apple' => Uri.parse('https://apps.apple.com/account/subscriptions'),
        'google' => Uri.parse(
          'https://play.google.com/store/account/subscriptions',
        ),
        _ => await data.account.api.manageSubscription(),
      };
    } on SyncFailure {
      throw const ShopProblem('Connect to the internet and try again.');
    }
    if (page == null || !await launchUrl(page)) {
      throw const ShopProblem(
        'The page could not be opened. Use the link in your receipt.',
      );
    }
    _wentToManage = true;
  });

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final shop = data.account.shop;
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: PageBody(
        maxWidth: 560,
        children: [
          if (_waiting case final text?)
            Panel(
              child: Row(
                spacing: 16,
                children: [
                  const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  Expanded(child: Text(text)),
                ],
              ),
            ),
          if (data.isSubscribed)
            ..._subscribed(data, theme)
          else ...[
            Text(
              data.entitlement == null || (data.freeDaysLeft ?? 0) > 0
                  ? 'Keep everything after your free month'
                  : data.closedBecause,
              style: theme.textTheme.headlineSmall,
            ),
            for (final (icon, text) in const [
              (
                Icons.calendar_month,
                'New exercise plans every week, adjusted to how you did',
              ),
              (Icons.restaurant, 'New meals and a grocery list every week'),
              (Icons.edit_calendar, 'Build your own exercise and diet plans'),
              (Icons.insights, 'See what a plan could do, from weeks to years'),
            ])
              Row(
                spacing: 12,
                children: [
                  Icon(icon, color: theme.colorScheme.primary),
                  Expanded(child: Text(text)),
                ],
              ),
            FutureBuilder(
              future: _prices,
              builder: (context, found) => _offer(data, shop, theme, found),
            ),
            const Text(
              'Without a subscription you keep all your data. Logging, progress and the plans you already have '
              'stay open.',
            ),
          ],
          Wrap(
            children: [
              TextButton(
                onPressed: _busy ? null : () => _lookAgain(shop),
                child: Text(
                  shop.restore == null ? 'Check again' : 'Restore purchases',
                ),
              ),
              for (final (label, page) in const [
                ('Terms of use', 'terms'),
                ('Privacy policy', 'privacy'),
              ])
                TextButton(
                  onPressed: () => openPage(context, page),
                  child: Text(label),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _subscribed(AccountData data, ThemeData theme) {
    final e = data.entitlement!;
    final where = switch (e.source) {
      'apple' => 'Paid through the App Store',
      'google' => 'Paid through Google Play',
      'stripe' => 'Paid by card',
      _ => 'Given to you',
    };
    return [
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('You are subscribed', style: theme.textTheme.titleLarge),
            Text(_until(data, e)),
            Text([where, if (e.period case final p?) 'every $p'].join(', ')),
            if (e.status == 'grace')
              const Text(
                'Everything stays open while the payment is tried again. Check your card where you subscribed.',
              ),
            if (e.source != null)
              FilledButton.tonal(
                onPressed: _busy ? null : () => _manage(data),
                child: const Text('Change or cancel'),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _offer(
    AccountData data,
    Shop shop,
    ThemeData theme,
    AsyncSnapshot<Map<Period, Price>?> found,
  ) {
    if (found.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (found.hasError) {
      return NoticePanel(
        title: 'Prices are not here yet',
        text: found.error is ShopProblem
            ? (found.error! as ShopProblem).message
            : 'Something went wrong. Try again shortly.',
        action: 'Try again',
        onAction: () => setState(() => _prices = shop.prices()),
      );
    }
    final prices = found.data;
    if (prices == null) {
      return const NoticePanel(
        title: 'Not open yet',
        text: 'Subscriptions cannot be bought in this version of the app yet.',
      );
    }
    final month = prices[Period.month]!, year = prices[Period.year]!;
    final saving = ((1 - year.amount / (month.amount * 12)) * 100).round();
    final chosen = prices[_period]!;
    final days = data.freeDaysLeft ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RadioGroup<Period>(
          groupValue: _period,
          onChanged: (p) => setState(() => _period = p!),
          child: Column(
            spacing: 8,
            children: [
              for (final (period, title, note) in [
                (
                  Period.year,
                  '${year.label} a year',
                  saving > 0 ? 'Costs $saving% less than paying monthly' : null,
                ),
                (Period.month, '${month.label} a month', null),
              ])
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  color: _period == period
                      ? theme.colorScheme.secondaryContainer
                      : null,
                  child: RadioListTile(
                    value: period,
                    title: Text(title, style: theme.textTheme.titleMedium),
                    subtitle: note == null ? null : Text(note),
                  ),
                ),
            ],
          ),
        ),
        if (days > 0)
          Text(
            'You still have $days free ${days == 1 ? 'day' : 'days'}, so there is no hurry. If you subscribe now, '
            'you pay today and your paid time starts today.',
          ),
        FilledButton(
          onPressed: _busy || _waiting != null ? null : () => _buy(shop),
          child: Text('Subscribe for ${chosen.label} a ${_period.name}'),
        ),
        Text(
          'You are charged ${chosen.label} now, and again every ${_period.name} until you cancel. '
          'Cancel any time, at least a day before it renews. You keep access until the paid time ends. '
          'Taxes may be added.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Opens one of our policy or help pages in the browser.
Future<void> openPage(BuildContext context, String name) async {
  final url = AccountScope.appOf(context).page(name);
  if (!await launchUrl(url, mode: LaunchMode.externalApplication) &&
      context.mounted) {
    showNotice(context, 'Open $url in your browser.');
  }
}
