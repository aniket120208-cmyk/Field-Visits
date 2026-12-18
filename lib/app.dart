import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'screens/today_screen.dart';
import 'state/visits_controller.dart';
import 'theme/app_theme.dart';

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key, required this.controller});

  final VisitsController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Field Visits',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) =>
          _AppFrame(child: child ?? const SizedBox.shrink()),
      home: TodayScreen(controller: controller),
    );
  }
}

class _AppFrame extends StatelessWidget {
  const _AppFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useFrame =
            constraints.maxWidth >= 760 && constraints.maxHeight >= 520;
        if (!useFrame) {
          return child;
        }

        final panelHeight = math.min(constraints.maxHeight - 36, 900.0);

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.deskTop, AppColors.deskBottom],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: -110,
                top: -120,
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFF8EB).withValues(alpha: 0.55),
                  ),
                ),
              ),
              Positioned(
                right: -90,
                bottom: -140,
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.forestTint.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: 442,
                  height: panelHeight,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF6EE),
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.2),
                        blurRadius: 56,
                        offset: const Offset(0, 26),
                      ),
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.07),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(41),
                    child: ColoredBox(color: AppColors.paper, child: child),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
