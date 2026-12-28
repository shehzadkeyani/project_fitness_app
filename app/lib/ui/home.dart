import 'package:material_ui/material_ui.dart';

import 'plan.dart';
import 'profile.dart';
import 'progress.dart';
import 'today.dart';
import 'widgets.dart';

/// The main tabs: along the bottom on a phone, in a sidebar on a wide window.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _tabs = [
    (icon: Icons.today_outlined, selected: Icons.today, label: 'Today'),
    (
      icon: Icons.calendar_month_outlined,
      selected: Icons.calendar_month,
      label: 'Plan',
    ),
    (icon: Icons.show_chart, selected: Icons.show_chart, label: 'Progress'),
    (icon: Icons.person_outline, selected: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    void select(int i) => setState(() => _tab = i);
    final page = switch (_tab) {
      0 => TodayTab(onShowProgress: () => select(2)),
      1 => const PlanTab(),
      2 => const ProgressTab(),
      _ => const ProfileTab(),
    };
    return Scaffold(
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  extended: true,
                  minExtendedWidth: 180,
                  selectedIndex: _tab,
                  onDestinationSelected: select,
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selected),
                        label: Text(t.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ],
            )
          : page,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: select,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.selected),
                    label: t.label,
                  ),
              ],
            ),
    );
  }
}

/// Opens [child] as its own page and closes it when the form is saved.
Future<void> openForm(
  BuildContext context,
  String title,
  Widget Function(VoidCallback close) child,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) =>
        FormPage(title: title, child: child(() => Navigator.of(context).pop())),
  ),
);
