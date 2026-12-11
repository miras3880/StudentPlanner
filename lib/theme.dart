import 'package:flutter/material.dart';

import 'models/task.dart';

class AppColors {
  static const primary = Color(0xFF484291);
  static const accent = Color(0xFF995070);
  static const bg = Color(0xFFF5F3FF);
  static const ink = Color(0xFF1E1B3A);
  static const muted = Color(0xFF645F76);
}

const headerGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF484291), Color(0xFF5849A0), Color(0xFF995070)],
);

enum PlannerPalette {
  today(0xFFFFD7AC, 0xFFFFF0DF, 0xFF883E21),
  tasks(0xFFCFC8FA, 0xFFF1EFFF, 0xFF504189),
  schedule(0xFFADE3D6, 0xFFE8F6F1, 0xFF196052),
  week(0xFFAECFF4, 0xFFE8F1FB, 0xFF315D88),
  stats(0xFFF1BBD5, 0xFFFAEAF2, 0xFF81395C);

  const PlannerPalette(this.tint, this.paper, this.ink);
  final int tint;
  final int paper;
  final int ink;

  Widget frame(Widget child) {
    final scheme = ColorScheme.fromSeed(seedColor: Color(ink));
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-1, -0.85),
          radius: 1.9,
          colors: [Color(tint), Color(paper)],
        ),
      ),
      child: Theme(
        data: buildTheme().copyWith(
          colorScheme: scheme,
          scaffoldBackgroundColor: Colors.transparent,
          appBarTheme: AppBarTheme(
            backgroundColor: Color(tint),
            foregroundColor: Color(ink),
            titleTextStyle: TextStyle(
              color: Color(ink),
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Color(ink).withValues(alpha: 0.16)),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorSchemeSeed: AppColors.primary,
  scaffoldBackgroundColor: AppColors.bg,
);

Color priorityColor(Priority p) {
  switch (p) {
    case Priority.high:
      return const Color(0xFFEF5350);
    case Priority.medium:
      return const Color(0xFFFFA726);
    case Priority.low:
      return const Color(0xFF26A69A);
  }
}

String priorityLabel(Priority p) {
  switch (p) {
    case Priority.high:
      return 'Жоғары';
    case Priority.medium:
      return 'Орташа';
    case Priority.low:
      return 'Төмен';
  }
}
