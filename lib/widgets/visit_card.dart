import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/visit.dart';
import '../theme/app_theme.dart';
import '../theme/outcome_style.dart';
import '../utils/date_format.dart';
import 'sync_badge.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, required this.onRetry});

  final Visit visit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final photoBytes = _decodePhoto(visit.photoBase64);
    final isFailed = visit.syncStatus == SyncStatus.failed;
    final error = visit.lastSyncError?.trim();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: visit.outcome.softColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  visit.outcome.icon,
                  size: 20,
                  color: visit.outcome.color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.shopName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.2,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        letterSpacing: -0.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          visit.outcome.label,
                          style: TextStyle(
                            fontSize: 11.8,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: visit.outcome.color,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 3,
                              height: 3,
                              decoration: const BoxDecoration(
                                color: AppColors.inkFaint,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatTime(visit.createdAt),
                              style: const TextStyle(
                                fontSize: 11.8,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SyncBadge(status: visit.syncStatus),
            ],
          ),
          if (photoBytes != null) ...[
            const SizedBox(height: 13),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.memory(
                  photoBytes,
                  fit: BoxFit.cover,
                  semanticLabel: 'Shop front photo for ${visit.shopName}',
                  errorBuilder: (context, error, stackTrace) {
                    return const _PhotoFallback();
                  },
                ),
              ),
            ),
          ],
          if (visit.hasNote) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                visit.note,
                style: const TextStyle(
                  fontSize: 13.2,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
          ],
          if (isFailed) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 15,
                  color: AppColors.rust,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${error == null || error.isEmpty ? 'Sync failed' : error} · retrying automatically',
                    style: const TextStyle(
                      fontSize: 11.4,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rust,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  key: ValueKey('retry-${visit.id}'),
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.rust,
                    backgroundColor: AppColors.rustBg,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paperDeep,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_rounded, color: AppColors.inkFaint, size: 26),
          SizedBox(height: 6),
          Text(
            'Photo unavailable',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

Uint8List? _decodePhoto(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  try {
    final bytes = base64Decode(raw);
    return bytes.isEmpty ? null : bytes;
  } catch (_) {
    return null;
  }
}
