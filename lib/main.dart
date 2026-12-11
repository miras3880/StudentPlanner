import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/task_provider.dart';
import 'screens/tasks_screen.dart';
import 'screens/today_screen.dart';
import 'theme.dart';

import 'screens/schedule_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/week_screen.dart';

import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('Notification init error: $e');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider()..load(),
      child: const StudentPlannerApp(),
    ),
  );
}

class StudentPlannerApp extends StatelessWidget {
  const StudentPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Planner',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _pages = const [
    TodayScreen(),
    TasksScreen(),
    ScheduleScreen(),
    WeekScreen(),
    StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _pages.length; i++)
            PlannerPalette.values[i].frame(_pages[i]),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? AppColors.ink
                  : Colors.white70,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFF24223A),
          indicatorColor: Color(PlannerPalette.values[_index].tint),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              label: "Бүгін",
            ),
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              label: 'Тапсырмалар',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Кесте',
            ),
            NavigationDestination(
              icon: Icon(Icons.view_week_outlined),
              label: 'Апта',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              label: 'Статистика',
            ),
          ],
        ),
      ),
    );
  }
}
