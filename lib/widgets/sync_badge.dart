import 'package:flutter/material.dart';

import '../models/visit.dart';
import '../theme/app_theme.dart';

class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final foreground = switch (status) {
      SyncStatus.synced => AppColors.green,
      SyncStatus.pending => AppColors.amber,
      SyncStatus.syncing => AppColors.forest,
      SyncStatus.failed => AppColors.rust,
    };
    final background = switch (status) {
      SyncStatus.synced => AppColors.greenBg,
      SyncStatus.pending => AppColors.amberBg,
      SyncStatus.syncing => AppColors.forestTint,
      SyncStatus.failed => AppColors.rustBg,
    };
    final icon = switch (status) {
      SyncStatus.synced => Icons.check_circle_rounded,
      SyncStatus.pending => Icons.schedule_rounded,
      SyncStatus.syncing => Icons.sync_rounded,
      SyncStatus.failed => Icons.error_rounded,
    };

    return Semantics(
      label: 'Sync status: ${status.label}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (status == SyncStatus.syncing)
                SizedBox(
                  width: 11,
                  height: 11,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    valueColor: AlwaysStoppedAnimation<Color>(foreground),
                  ),
                )
              else
                Icon(icon, size: 13.5, color: foreground),
              const SizedBox(width: 5),
              Text(
                status.label,
                style: TextStyle(
                  fontSize: 11.2,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                  letterSpacing: -0.1,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
