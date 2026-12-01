import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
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

/// Main home dashboard showing personalized greeting, resume prompt,
/// quick actions, and live/demo learning progress cards.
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
            vertical: AppConstants.spacingBase,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusBanner(context, isLiveBackend),
              const SizedBox(height: AppConstants.spacingMd),

              _buildWelcomeCard(context, ref, userAsync),
              const SizedBox(height: AppConstants.spacingBase),

              _buildProgressSection(
                context,
                ref,
                isLiveBackend: isLiveBackend,
                liveSummaryAsync: liveSummaryAsync,
                demoProgressAsync: demoProgressAsync,
              ),
              const SizedBox(height: AppConstants.spacingBase),

              TipBanner(tipText: l10n.dashboardTipText),
              const SizedBox(height: AppConstants.spacingXl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBanner(BuildContext context, bool isLive) {
    final l10n = context.l10n;
    if (isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.box3Background,
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          border: Border.all(
            color: AppColors.success.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_done_rounded,
              size: 13,
              color: AppColors.success,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n.dashboardLiveBanner,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 13,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.dashboardDemoBanner,
              style: AppTextStyles.label.copyWith(
                color: AppColors.primaryDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(
    BuildContext context,
    WidgetRef ref,
    AsyncValue userAsync,
  ) {
    final l10n = context.l10n;
    final userName = userAsync.when(
      data: (user) => (user?.name as String?)?.trim().isNotEmpty == true
          ? user!.name as String
          : l10n.commonStudent,
      loading: () => l10n.commonStudent,
      error: (e, s) => l10n.commonStudent,
    );
    final resumeState = ref.watch(resumeLearningStateProvider).value;

    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'S',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboardWelcomeUser(userName),
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 19,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.dashboardRoleCandidate,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            l10n.dashboardIntroText,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),

          if (resumeState != null &&
              resumeState.lastQuestionNumber != null) ...[
            InkWell(
              onTap: () {
                context.push(
                  '/learning/question/${resumeState.lastQuestionNumber}?id=${resumeState.lastQuestionId}',
                  extra: resumeState.lastQuestionId,
                );
              },
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              child: Container(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(37, 99, 235, 0.08),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dashboardContinueLearning,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.dashboardResumeQuestion(
                              resumeState.lastQuestionNumber!,
                              resumeState.lastModuleCode,
                            ),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
          ],

          DashboardActionButton(
            emoji: '🧠',
            icon: Icons.psychology_outlined,
            label: l10n.dashboardActionPracticeTitle,
            subtitle: l10n.dashboardActionPracticeSubtitle,
            onTap: () => context.go('/learning'),
          ),
          const SizedBox(height: AppConstants.spacingSm),

          DashboardActionButton(
            emoji: '📝',
            icon: Icons.assignment_outlined,
            label: l10n.dashboardActionPreCheckTitle,
            subtitle: l10n.dashboardActionPreCheckSubtitle,
            onTap: () => context.go('/preliminary-check'),
          ),
          const SizedBox(height: AppConstants.spacingSm),

          DashboardActionButton(
            emoji: '📊',
            icon: Icons.leaderboard_outlined,
            label: l10n.dashboardActionStatsTitle,
            subtitle: l10n.dashboardActionStatsSubtitle,
            onTap: () => context.push('/exam-history'),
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
                runSpacing: 4,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Flexible(
                          child: Text(
                            l10n.dashboardProgressTitle,
                            style: AppTextStyles.h2.copyWith(fontSize: 17),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/progress'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.dashboardProgressViewDetails,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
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
