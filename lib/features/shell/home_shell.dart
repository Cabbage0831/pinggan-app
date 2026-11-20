import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../today/today_screen.dart';

/// The five tabs from the designs. Tabs not built yet say which build
/// item brings them.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _tabs = [
    (icon: Icons.track_changes, label: 'Today'),
    (icon: Icons.add, label: 'Log food'),
    (icon: Icons.fitness_center, label: 'Workout'),
    (icon: Icons.bar_chart, label: 'Progress'),
    (icon: Icons.tune, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          TodayScreen(),
          _NotBuiltYet(title: 'Log food', when: 'build item 3'),
          _NotBuiltYet(title: 'Workout', when: 'build item 6'),
          _NotBuiltYet(title: 'Progress', when: 'build item 7'),
          _NotBuiltYet(title: 'Settings', when: 'build item 8'),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(icon: Icon(t.icon), label: t.label),
          ],
        ),
      ),
    );
  }
}

class _NotBuiltYet extends StatelessWidget {
  const _NotBuiltYet({required this.title, required this.when});
  final String title;
  final String when;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.headlineLarge),
            const SizedBox(height: 8),
            Text('Coming in $when.', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
