import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/data/backend_learning_repository.dart';
import '../../learning/data/firestore_learning_repository.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../progress/domain/learning_progress.dart';
import '../../progress/domain/student_learning_summary.dart';
import '../../progress/presentation/progress_providers.dart';
import 'widgets/dashboard_action_button.dart';
import 'widgets/status_card.dart';
import 'widgets/tip_banner.dart';

/// Flagship Home Study Cockpit showing animated readiness ring, live streak,
/// resume learning banner, tactile quick actions, and mastery status cards.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserProvider);
    final isDemoMode = ref.watch(isDemoModeProvider);
    final learningRepo = ref.watch(learningRepositoryProvider);
    final isLiveBackend =
        (learningRepo is BackendLearningRepository ||
            learningRepo is FirestoreLearningRepository) &&
        !isDemoMode;

    final liveSummaryAsync = isLiveBackend
        ? ref.watch(studentLearningSummaryProvider)
        : null;
    final demoProgressAsync = isLiveBackend
        ? null
        : ref.watch(learningProgressProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentUserProvider);
          if (isLiveBackend) {
            ref.invalidate(studentProgressMapProvider);
            ref.invalidate(bookmarksListProvider);
            ref.invalidate(examHistoryProvider);
            ref.invalidate(studentLearningSummaryProvider);
          } else {
            await ref.read(learningProgressProvider.notifier).refresh();
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingBase,
            vertical: AppConstants.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StaggeredEntrance(
                index: 0,
                child: _buildHeroCockpitCard(
                  context,
                  ref,
                  userAsync: userAsync,
                  isLiveBackend: isLiveBackend,
                  liveSummary: liveSummaryAsync?.value,
                  demoProgress: demoProgressAsync?.value,
                ),
              ),
              const SizedBox(height: AppConstants.spacingBase),

              StaggeredEntrance(
                index: 1,
                child: Column(
                  children: [
                    DashboardActionButton(
                      emoji: '🧠',
                      icon: Icons.psychology_rounded,
                      accentColor: AppColors.primary,
                      label: l10n.dashboardActionPracticeTitle,
                      subtitle: l10n.dashboardActionPracticeSubtitle,
                      onTap: () => context.go('/learning'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    DashboardActionButton(
                      emoji: '📝',
                      icon: Icons.assignment_turned_in_rounded,
                      accentColor: AppColors.accentTeal,
                      label: l10n.dashboardActionPreCheckTitle,
                      subtitle: l10n.dashboardActionPreCheckSubtitle,
                      onTap: () => context.go('/preliminary-check'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    DashboardActionButton(
                      emoji: '📊',
                      icon: Icons.leaderboard_rounded,
                      accentColor: AppColors.accentIndigo,
                      label: l10n.dashboardActionStatsTitle,
                      subtitle: l10n.dashboardActionStatsSubtitle,
                      onTap: () => context.push('/exam-history'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingBase),

              StaggeredEntrance(
                index: 2,
                child: _buildProgressSection(
                  context,
                  ref,
                  isLiveBackend: isLiveBackend,
                  liveSummaryAsync: liveSummaryAsync,
                  demoProgressAsync: demoProgressAsync,
                ),
              ),
              const SizedBox(height: AppConstants.spacingBase),

              StaggeredEntrance(
                index: 3,
                child: TipBanner(tipText: l10n.dashboardTipText),
              ),
              const SizedBox(height: AppConstants.spacingXl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCockpitCard(
    BuildContext context,
    WidgetRef ref, {
    required AsyncValue userAsync,
    required bool isLiveBackend,
    StudentLearningSummary? liveSummary,
    LearningProgress? demoProgress,
  }) {
    final l10n = context.l10n;
    final userName = userAsync.when(
      data: (user) => (user?.name as String?)?.trim().isNotEmpty == true
          ? user!.name as String
          : l10n.commonStudent,
      loading: () => l10n.commonStudent,
      error: (e, s) => l10n.commonStudent,
    );
    final resumeState = ref.watch(resumeLearningStateProvider).value;

    final double readinessFraction;
    final int streakDays;
    if (isLiveBackend && liveSummary != null) {
      readinessFraction = liveSummary.totalAvailableQuestions > 0
          ? (liveSummary.attemptedCount / liveSummary.totalAvailableQuestions)
                .clamp(0.0, 1.0)
          : 0.0;
      streakDays = liveSummary.learningStreakDays;
    } else if (demoProgress != null) {
      final total =
          demoProgress.box0QuestionsCount +
          demoProgress.subject1QuestionsCount +
          demoProgress.subject2QuestionsCount +
          demoProgress.subject3QuestionsCount;
      readinessFraction = total > 0
          ? (demoProgress.totalQuestionsAnswered / total).clamp(0.0, 1.0)
          : 0.0;
      streakDays = 0;
    } else {
      readinessFraction = 0.0;
      streakDays = 0;
    }
    final readinessPct = (readinessFraction * 100).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.heroDarkGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Subtle ambient radial glow orbs
            Positioned(
              right: -36,
              top: -36,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -40,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF34D399).withValues(alpha: 0.10),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingBase),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top pill strip: Environment status + optional streak badge
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildHeroStatusChip(context, isLiveBackend),
                      if (streakDays > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                            border: Border.all(
                              color: const Color(0xFFFBBF24).withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: Color(0xFFFBBF24),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.progressStreakDays(streakDays),
                                style: AppTextStyles.caption.copyWith(
                                  color: const Color(0xFFFEF3C7),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Greeting & Animated Circular Readiness Ring
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final showRing = constraints.maxWidth >= 260;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.dashboardWelcomeUser(userName),
                                  style: AppTextStyles.h1.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                    letterSpacing: -0.4,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  l10n.dashboardRoleCandidate,
                                  style: AppTextStyles.caption.copyWith(
                                    color: const Color(0xFFBFDBFE),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (showRing) ...[
                            const SizedBox(width: 12),
                            AnimatedReadinessRing(
                              progress: readinessFraction,
                              centerLabel: '$readinessPct%',
                              centerSubLabel: l10n.progressMetricAttempted,
                              size: 68,
                              strokeWidth: 6.5,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  Text(
                    l10n.dashboardIntroText,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.38,
                      fontSize: 13,
                    ),
                  ),

                  if (resumeState != null &&
                      resumeState.lastQuestionNumber != null) ...[
                    const SizedBox(height: 14),
                    TactileScaleTap(
                      onTap: () {
                        context.push(
                          '/learning/question/${resumeState.lastQuestionNumber}?id=${resumeState.lastQuestionId}',
                          extra: resumeState.lastQuestionId,
                        );
                      },
                      pressedScale: 0.98,
                      enableHaptics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(15, 23, 42, 0.16),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                gradient: AppColors.primaryActionGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.dashboardContinueLearning,
                                    style: AppTextStyles.label.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    l10n.dashboardResumeQuestion(
                                      resumeState.lastQuestionNumber!,
                                      resumeState.lastModuleCode,
                                    ),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11.5,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.primarySubtle,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroStatusChip(BuildContext context, bool isLive) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: isLive
            ? const Color(0xFF10B981).withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(
          color: isLive
              ? const Color(0xFF34D399).withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLive ? Icons.cloud_done_rounded : Icons.verified_user_outlined,
            size: 12.5,
            color: isLive ? const Color(0xFF6EE7B7) : const Color(0xFFBAE6FD),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isLive ? l10n.dashboardLiveBanner : l10n.dashboardDemoBanner,
              style: AppTextStyles.label.copyWith(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    WidgetRef ref, {
    required bool isLiveBackend,
    AsyncValue<StudentLearningSummary>? liveSummaryAsync,
    AsyncValue<LearningProgress>? demoProgressAsync,
  }) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryActionGradient,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Flexible(
                          child: Text(
                            l10n.dashboardProgressTitle,
                            style: AppTextStyles.h2.copyWith(fontSize: 16.5),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/progress'),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primarySubtle,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.dashboardProgressViewDetails,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppConstants.spacingBase),

          if (isLiveBackend && liveSummaryAsync != null)
            liveSummaryAsync.when(
              data: (summary) => _buildLiveCardsLayout(context, summary),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
              error: (err, stack) =>
                  _buildErrorCard(context, ref, err.toString(), isLive: true),
            )
          else if (demoProgressAsync != null)
            demoProgressAsync.when(
              data: (progress) => _buildDemoCardsLayout(context, progress),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
              error: (err, stack) =>
                  _buildErrorCard(context, ref, err.toString(), isLive: false),
            ),
        ],
      ),
    );
  }

  Widget _buildLiveCardsLayout(
    BuildContext context,
    StudentLearningSummary summary,
  ) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          StatusCard(
            title: l10n.progressMetricReviewed,
            questionCount: summary.reviewedCount,
            statusLabel: l10n.progressMetricReviewedSub,
            indicatorColor: AppColors.box3,
            isActive: summary.reviewedCount > 0,
            onTap: () => context.go('/progress'),
          ),
          StatusCard(
            title: l10n.progressMetricAttempted,
            questionCount: summary.attemptedCount,
            statusLabel: l10n.progressMetricAttemptedSub,
            indicatorColor: AppColors.box1,
            isActive: summary.attemptedCount > 0,
            onTap: () => context.go('/progress'),
          ),
          StatusCard(
            title: l10n.progressMetricViewed,
            questionCount: summary.viewedCount,
            statusLabel: l10n.progressMetricViewedSub,
            indicatorColor: AppColors.primary,
            isActive: summary.viewedCount > 0,
            onTap: () => context.go('/learning'),
          ),
          StatusCard(
            title: l10n.progressMetricAvailable,
            questionCount: summary.totalAvailableQuestions,
            statusLabel: l10n.progressMetricAvailableSub,
            indicatorColor: AppColors.box0,
            isActive: true,
            onTap: () => context.go('/learning'),
          ),
        ];

        if (constraints.maxWidth < 240) {
          return Column(
            children: [
              cards[0],
              const SizedBox(height: AppConstants.spacingSm),
              cards[1],
              const SizedBox(height: AppConstants.spacingSm),
              cards[2],
              const SizedBox(height: AppConstants.spacingSm),
              cards[3],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(child: cards[1]),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Row(
              children: [
                Expanded(child: cards[2]),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(child: cards[3]),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildDemoCardsLayout(
    BuildContext context,
    LearningProgress progress,
  ) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          StatusCard(
            title: l10n.dashboardBox0Title,
            questionCount: progress.box0QuestionsCount,
            statusLabel: l10n.dashboardBox0Label,
            indicatorColor: AppColors.box0,
            isActive: true,
            onTap: () => context.go('/learning'),
          ),
          StatusCard(
            title: l10n.dashboardSubject1Title,
            questionCount: progress.subject1QuestionsCount,
            statusLabel: l10n.dashboardSubject1Label,
            indicatorColor: AppColors.box1,
            isActive: progress.subject1QuestionsCount > 0,
            onTap: () => context.go('/learning'),
          ),
          StatusCard(
            title: l10n.dashboardSubject2Title,
            questionCount: progress.subject2QuestionsCount,
            statusLabel: l10n.dashboardSubject2Label,
            indicatorColor: AppColors.box2,
            isActive: progress.subject2QuestionsCount > 0,
            onTap: () => context.go('/learning'),
          ),
          StatusCard(
            title: l10n.dashboardSubject3Title,
            questionCount: progress.subject3QuestionsCount,
            statusLabel: l10n.dashboardSubject3Label,
            indicatorColor: AppColors.box3,
            isActive: progress.subject3QuestionsCount > 0,
            onTap: () => context.go('/learning'),
          ),
        ];

        if (constraints.maxWidth < 240) {
          return Column(
            children: [
              cards[0],
              const SizedBox(height: AppConstants.spacingSm),
              cards[1],
              const SizedBox(height: AppConstants.spacingSm),
              cards[2],
              const SizedBox(height: AppConstants.spacingSm),
              cards[3],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(child: cards[1]),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Row(
              children: [
                Expanded(child: cards[2]),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(child: cards[3]),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    WidgetRef ref,
    String error, {
    required bool isLive,
  }) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      decoration: BoxDecoration(
        color: AppColors.logoutBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.dashboardErrorLoadProgress,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              if (isLive) {
                ref.invalidate(studentProgressMapProvider);
                ref.invalidate(studentLearningSummaryProvider);
              } else {
                ref.invalidate(learningProgressProvider);
              }
            },
            icon: const Icon(Icons.refresh, size: 16),
            label: Text(l10n.commonRetry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}
