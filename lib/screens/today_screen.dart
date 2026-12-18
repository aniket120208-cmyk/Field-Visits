import 'package:flutter/material.dart';

import '../state/visits_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/network_banner.dart';
import '../widgets/storefront_art.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.controller});

  final VisitsController controller;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  Future<void> _openLogVisit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => LogVisitScreen(controller: widget.controller),
      ),
    );
    if (!mounted || saved != true) {
      return;
    }

    final offline = !widget.controller.isOnline;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF9BD8B8),
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                offline
                    ? 'Saved on this phone. It will sync when you reconnect.'
                    : 'Saved on this phone. Syncing now.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHowItWorks() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => const _HowItWorksSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            if (controller.isLoading) {
              return const _LoadingView();
            }

            final visits = controller.todayVisits;
            final synced = visits
                .where((visit) => visit.syncStatus.isSynced)
                .length;
            final waiting = visits.length - synced;
            final earlier = controller.earlierVisitsCount;
            final compact = MediaQuery.sizeOf(context).height < 700;

            return RefreshIndicator(
              color: AppColors.forest,
              backgroundColor: AppColors.card,
              onRefresh: controller.syncPending,
              child: ListView(
                key: const PageStorageKey<String>('today-list'),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(22, 14, 22, compact ? 16 : 22),
                children: [
                  _TodayHeader(onInfo: _showHowItWorks),
                  SizedBox(height: compact ? 12 : 20),
                  Text(
                    formatEyebrowDate(controller.currentTime),
                    style: const TextStyle(
                      fontSize: 10.8,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: AppColors.forest,
                      letterSpacing: 1.35,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const _Headline(),
                  SizedBox(height: compact ? 11 : 17),
                  NetworkBanner(
                    isOnline: controller.isOnline,
                    onToggle: () => controller.setOnline(!controller.isOnline),
                  ),
                  SizedBox(height: compact ? 14 : 22),
                  _LogSectionHeader(
                    total: visits.length,
                    synced: synced,
                    waiting: waiting,
                  ),
                  const SizedBox(height: 11),
                  if (visits.isEmpty)
                    _EmptyState(compact: compact)
                  else
                    for (var index = 0; index < visits.length; index++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: index == visits.length - 1 ? 0 : 12,
                        ),
                        child: _AnimatedVisitEntry(
                          key: ValueKey<String>('visit-${visits[index].id}'),
                          child: VisitCard(
                            visit: visits[index],
                            onRetry: () =>
                                controller.retryVisit(visits[index].id),
                          ),
                        ),
                      ),
                  if (earlier > 0) ...[
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 14,
                          color: AppColors.inkFaint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$earlier earlier ${earlier == 1 ? 'visit' : 'visits'} saved on this phone',
                          style: const TextStyle(
                            fontSize: 11.4,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _BottomCta(onPressed: _openLogVisit),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.onInfo});

  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.forest.withValues(alpha: 0.22),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Field Visits',
              style: TextStyle(
                fontSize: 14.2,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'OFFLINE-FIRST VISIT LOG',
              style: TextStyle(
                fontSize: 8.8,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.inkFaint,
                letterSpacing: 1.05,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          key: const ValueKey('how-it-works-button'),
          onPressed: onInfo,
          tooltip: 'How syncing works',
          icon: const Icon(Icons.info_outline_rounded, size: 19),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 38, height: 38),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.inkSoft,
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            "Today's",
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontSize: 49,
              height: 1.05,
              color: AppColors.ink,
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(width: 10),
          Text(
            'visits',
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontStyle: FontStyle.italic,
              fontSize: 49,
              height: 1.05,
              color: AppColors.forest,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogSectionHeader extends StatelessWidget {
  const _LogSectionHeader({
    required this.total,
    required this.synced,
    required this.waiting,
  });

  final int total;
  final int synced;
  final int waiting;

  @override
  Widget build(BuildContext context) {
    final allSynced = waiting == 0;
    return Row(
      children: [
        const Text(
          "TODAY'S LOG",
          style: TextStyle(
            fontSize: 10.8,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.inkSoft,
            letterSpacing: 1.35,
          ),
        ),
        const Spacer(),
        if (total > 0) ...[
          Icon(
            allSynced ? Icons.cloud_done_rounded : Icons.cloud_sync_rounded,
            size: 14,
            color: allSynced ? AppColors.green : AppColors.amber,
          ),
          const SizedBox(width: 5),
          Text(
            allSynced
                ? 'All $total synced'
                : '$synced synced · $waiting waiting',
            style: TextStyle(
              fontSize: 11.2,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: allSynced ? AppColors.green : AppColors.amber,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: compact
          ? const EdgeInsets.fromLTRB(20, 16, 20, 18)
          : const EdgeInsets.fromLTRB(24, 22, 24, 26),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          if (compact)
            const SizedBox(
              width: 156,
              height: 106,
              child: FittedBox(fit: BoxFit.contain, child: StorefrontArt()),
            )
          else
            const StorefrontArt(),
          SizedBox(height: compact ? 6 : 8),
          Text(
            'No visits yet today',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'InstrumentSerif',
              fontSize: compact ? 28 : 32,
              height: 1.1,
              color: AppColors.ink,
            ),
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            "Your first stop starts here. Tap Log a visit after each shop — it's saved on this phone before it ever needs signal.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 12.4 : 13,
              height: compact ? 1.42 : 1.5,
              fontWeight: FontWeight.w500,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedVisitEntry extends StatelessWidget {
  const _AnimatedVisitEntry({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _BottomCta extends StatelessWidget {
  const _BottomCta({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border(
          top: BorderSide(color: AppColors.line.withValues(alpha: 0.75)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(22, 11, 22, 12),
      child: SafeArea(
        top: false,
        child: FilledButton.icon(
          key: const ValueKey('log-visit-button'),
          onPressed: onPressed,
          icon: const Icon(Icons.add_rounded, size: 22),
          label: const Text('Log a visit'),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 18),
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksSheet extends StatelessWidget {
  const _HowItWorksSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'HOW SYNCING WORKS',
              style: TextStyle(
                fontSize: 10.5,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: AppColors.forest,
                letterSpacing: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Built for dead zones.',
              style: TextStyle(
                fontFamily: 'InstrumentSerif',
                fontSize: 36,
                height: 1.08,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Field Visits saves first and syncs second. Nothing waits on a signal to be written down.',
              style: TextStyle(
                fontSize: 13.2,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 20),
            const _InfoStep(
              number: '1',
              title: 'Saved before synced',
              body: 'Every visit, note and photo is written to this phone first. Closing the app will not lose it.',
            ),
            const SizedBox(height: 14),
            const _InfoStep(
              number: '2',
              title: 'A local stub plays the server',
              body: 'Sync runs against a fake endpoint inside the app. Use the network banner to simulate signal loss and watch it fail.',
            ),
            const SizedBox(height: 14),
            const _InfoStep(
              number: '3',
              title: 'Failures retry on their own',
              body: 'Waits grow from 2s to 30s between attempts. Reconnecting retries immediately, and Retry is always available on a failed visit.',
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    size: 16,
                    color: AppColors.inkSoft,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo setup: on-device storage, local stub endpoint, simulated network.',
                      style: TextStyle(
                        fontSize: 11.4,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoStep extends StatelessWidget {
  const _InfoStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.forestTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  letterSpacing: -0.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 12.4,
                  height: 1.48,
                  fontWeight: FontWeight.w500,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
