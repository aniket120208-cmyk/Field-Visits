import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NetworkBanner extends StatelessWidget {
  const NetworkBanner({
    super.key,
    required this.isOnline,
    required this.onToggle,
  });

  final bool isOnline;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final background = isOnline ? AppColors.card : AppColors.amberBg;
    final border = isOnline ? AppColors.line : AppColors.amberLine;
    final iconBackground = isOnline
        ? AppColors.forestTint
        : const Color(0xFFF5DFB7);
    final iconColor = isOnline ? AppColors.forest : AppColors.amber;

    return Tooltip(
      message: 'Demo control: toggle the simulated network',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                size: 19,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isOnline ? "You're online" : "You're offline",
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isOnline
                        ? 'Visits sync automatically.'
                        : 'Saved here. Sync resumes when you reconnect.',
                    style: TextStyle(
                      fontSize: 11.2,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: isOnline
                          ? AppColors.inkSoft
                          : AppColors.amber.withValues(alpha: 0.95),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              key: const ValueKey('network-toggle'),
              onPressed: onToggle,
              style: TextButton.styleFrom(
                foregroundColor: isOnline ? AppColors.inkSoft : Colors.white,
                backgroundColor: isOnline ? AppColors.paper : AppColors.forest,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isOnline ? AppColors.line : AppColors.forest,
                  ),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
              child: Text(isOnline ? 'Go offline' : 'Reconnect'),
            ),
          ],
        ),
      ),
    );
  }
}
