import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'courses_screen.dart';
import 'reminder_screen.dart';
import 'summary_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});
  final AppState state;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      CoursesScreen(state: widget.state),
      SummaryScreen(state: widget.state),
      ReminderScreen(state: widget.state),
    ];
    const d = [
      (Icons.menu_book_outlined, 'Courses'),
      (Icons.insights_outlined, 'Summary'),
      (Icons.alarm, 'Reminder'),
    ];
    return LayoutBuilder(builder: (context, c) {
      final body = IndexedStack(index: _i, children: pages);
      if (c.maxWidth >= 720) {
        return Scaffold(
          body: Row(children: [
            NavigationRail(
              selectedIndex: _i,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => setState(() => _i = i),
              destinations: [
                for (final x in d) NavigationRailDestination(icon: Icon(x.$1), label: Text(x.$2))
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ]),
        );
      }
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (i) => setState(() => _i = i),
          destinations: [for (final x in d) NavigationDestination(icon: Icon(x.$1), label: x.$2)],
        ),
      );
    });
  }
}
