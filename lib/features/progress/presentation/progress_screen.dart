import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../../authentication/data/firebase_auth_repository.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/domain/topic_localization_resolver.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../localization/presentation/language_providers.dart';
import '../data/firestore_learning_progress_repository.dart';
import '../data/practice_activity_repository.dart';
import '../domain/learning_progress.dart';
import '../domain/student_learning_summary.dart';
import '../domain/student_question_progress.dart';
import 'progress_providers.dart';
import 'widgets/subject_distribution_chart.dart';
import 'widgets/topic_progress_card.dart';

/// Progress Dashboard and Learning Analytics Screen.
///
/// - Live mode: Displays real-time saved question progress, verified answer accuracy
///   (practice checks + backend exam results), topic completion across real catalog
///   counts, latest exam summary, bookmarks, offline cached state, and recent activity.
/// - Offline Demo mode: Displays localized Leitner box distribution and mock topics.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key, this.forceLiveView});

  /// Optional test hook allowing unit tests to verify the live Progress view
  /// without instantiating platform Firebase channels.
  final bool? forceLiveView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemoMode = ref.watch(isDemoModeProvider);
    final authRepo = ref.watch(authRepositoryProvider);
    final progressRepo = ref.watch(learningProgressRepositoryProvider);
    final isLive = forceLiveView ??
        (!isDemoMode &&
            (authRepo is FirebaseAuthRepository ||
                progressRepo is FirestoreLearningProgressRepository));

    if (!isLive) {
      return _buildDemoModeScaffold(context, ref);
    }

    return _buildLiveFirebaseScaffold(context, ref);
  }

  // ===========================================================================
  // LIVE VERIFIED LEARNING PROGRESS VIEW
  // ===========================================================================

  Widget _buildLiveFirebaseScaffold(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summaryAsync = ref.watch(studentLearningSummaryProvider);
    final practiceOutcomes =
        ref.watch(practiceActivityMapProvider).value ??
        const <String, PracticeQuestionOutcome>{};

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(studentProgressMapProvider);
            ref.invalidate(bookmarksListProvider);
            ref.invalidate(practiceActivityMapProvider);
            ref.invalidate(examHistoryProvider);
            ref.invalidate(classQuestionsProvider('GW'));
            ref.invalidate(classQuestionsProvider('B'));
            ref.invalidate(studentLearningSummaryProvider);
          },
          child: summaryAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: AppConstants.spacingBase),
                    Text(l10n.progressFailedLoad, style: AppTextStyles.h3),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.spacingBase),
                    AppButton(
                      label: l10n.commonRetry,
                      isFullWidth: false,
                      onPressed: () {
                        ref.invalidate(studentProgressMapProvider);
                        ref.invalidate(studentLearningSummaryProvider);
                      },
                    ),
                  ],
                ),
              ),
            ),
            data: (summary) {
              final reviewedRatio = summary.totalAvailableQuestions > 0
                  ? (summary.reviewedCount / summary.totalAvailableQuestions)
                        .clamp(0.0, 1.0)
                  : 0.0;
              final masteryPct = (reviewedRatio * 100.0).round();

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Readiness & Analytics Header Card
                    StaggeredEntrance(
                      index: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: AppColors.heroDarkGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryDark.withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -30,
                                top: -30,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF34D399).withValues(
                                      alpha: 0.14,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(
                                  AppConstants.spacingBase,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        _buildConnectionBadge(
                                          context,
                                          summary.isOfflineOrCached,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 4.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF59E0B)
                                                .withValues(alpha: 0.18),
                                            borderRadius: BorderRadius.circular(
                                              AppConstants.radiusPill,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFFBBF24)
                                                  .withValues(alpha: 0.45),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons
                                                    .local_fire_department_rounded,
                                                size: 13,
                                                color: Color(0xFFFBBF24),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${l10n.progressStreakLabel}: ${l10n.progressStreakDays(summary.learningStreakDays)}',
                                                style: AppTextStyles.caption
                                                    .copyWith(
                                                      color: const Color(
                                                        0xFFFEF3C7,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 10.5,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final showRing =
                                            constraints.maxWidth >= 260;
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    l10n.progressTitle,
                                                    style: AppTextStyles.h1
                                                        .copyWith(
                                                          color: Colors.white,
                                                          fontSize: 21,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    l10n.progressLiveSubtitle,
                                                    style: AppTextStyles
                                                        .bodySmall
                                                        .copyWith(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.82,
                                                              ),
                                                          height: 1.38,
                                                          fontSize: 12.5,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (showRing) ...[
                                              const SizedBox(width: 12),
                                              AnimatedReadinessRing(
                                                progress: reviewedRatio,
                                                centerLabel: '$masteryPct%',
                                                centerSubLabel:
                                                    l10n.progressMetricReviewed,
                                                size: 72,
                                                strokeWidth: 7,
                                              ),
                                            ],
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Core Metrics Card (Attempted / Reviewed / In-Progress / Viewed)
                    StaggeredEntrance(
                      index: 1,
                      child: _buildLiveOverviewCard(context, summary),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Verified Accuracy & Study Streak Card
                    StaggeredEntrance(
                      index: 2,
                      child: _buildAccuracyAndStreakCard(context, summary),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Category Breakdown (Real GW / B totals + Bookmarks)
                    StaggeredEntrance(
                      index: 3,
                      child: _buildCategoryBreakdownCard(context, summary),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Topic-wise Progress & Completed Topics
                    _LiveTopicsBreakdownSection(summary: summary),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Latest Exam Result Summary + History link
                    _buildLatestExamCard(context, summary),
                    const SizedBox(height: AppConstants.spacingBase),

                    // Recent Question Activity
                    _buildRecentActivitySection(
                      context,
                      ref,
                      summary,
                      practiceOutcomes,
                    ),

                    const SizedBox(height: AppConstants.spacingXl),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionBadge(BuildContext context, bool isOfflineOrCached) {
    final l10n = context.l10n;
    final bg = isOfflineOrCached
        ? const Color(0xFFF59E0B).withValues(alpha: 0.2)
        : const Color(0xFF10B981).withValues(alpha: 0.18);
    final borderColor = isOfflineOrCached
        ? const Color(0xFFFBBF24).withValues(alpha: 0.45)
        : const Color(0xFF34D399).withValues(alpha: 0.45);
    final fgColor = isOfflineOrCached
        ? const Color(0xFFFDE68A)
        : const Color(0xFF6EE7B7);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOfflineOrCached
                ? Icons.cloud_off_rounded
                : Icons.cloud_done_rounded,
            size: 13,
            color: fgColor,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isOfflineOrCached
                  ? l10n.progressOfflineCachedBadge
                  : l10n.progressLiveBadge,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOverviewCard(
    BuildContext context,
    StudentLearningSummary summary,
  ) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.progressDemoOverallStats,
                  style: AppTextStyles.h3,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${summary.totalAvailableQuestions} ${l10n.commonQuestionsUnit(summary.totalAvailableQuestions)}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingBase),
          Row(
            children: [
              Expanded(
                child: _buildLiveCounterTile(
                  label: l10n.progressMetricAttempted,
                  count: summary.attemptedCount,
                  subLabel: l10n.progressMetricAttemptedSub,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: _buildLiveCounterTile(
                  label: l10n.progressMetricReviewed,
                  count: summary.reviewedCount,
                  subLabel: l10n.progressMetricReviewedSub,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Expanded(
                child: _buildLiveCounterTile(
                  label: l10n.progressMetricInProgress,
                  count: summary.inProgressCount,
                  subLabel: l10n.progressMetricInProgressSub,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: _buildLiveCounterTile(
                  label: l10n.progressMetricViewed,
                  count: summary.viewedCount,
                  subLabel: l10n.progressMetricViewedSub,
                  color: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveCounterTile({
    required String label,
    required int count,
    required String subLabel,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          AnimatedCounterText(
            value: count,
            style: AppTextStyles.h1.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subLabel,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyAndStreakCard(
    BuildContext context,
    StudentLearningSummary summary,
  ) {
    final l10n = context.l10n;
    final hasGraded = summary.totalGradedAnswers > 0;
    final accuracyPct = summary.accuracyPercentage;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                size: 18,
                color: AppColors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.progressAccuracyCardTitle,
                  style: AppTextStyles.h3,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.progressStreakLabel}: ${l10n.progressStreakDays(summary.learningStreakDays)}',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFF92400E),
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          if (!hasGraded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                l10n.progressAccuracyNoGraded,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _buildAccuracyStatTile(
                    label: l10n.progressCorrectLabel,
                    value: '${summary.correctAnswersCount}',
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: _buildAccuracyStatTile(
                    label: l10n.progressIncorrectLabel,
                    value: '${summary.incorrectAnswersCount}',
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: _buildAccuracyStatTile(
                    label: l10n.progressAccuracyLabel,
                    value: '${accuracyPct!.toStringAsFixed(0)}%',
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAccuracyStatTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.h2.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownCard(
    BuildContext context,
    StudentLearningSummary summary,
  ) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.progressModuleBreakdownTitle, style: AppTextStyles.h3),
          const SizedBox(height: AppConstants.spacingBase),

          // GW Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'GW (${l10n.progressCategoryGw})',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${summary.gwReviewedCount} / ${summary.gwTotalQuestions}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedLinearBar(
            value: summary.gwCompletionPercentage,
            height: 8,
            gradient: AppColors.primaryActionGradient,
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // B Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'B (${l10n.progressCategoryB})',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${summary.bReviewedCount} / ${summary.bTotalQuestions}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedLinearBar(
            value: summary.bCompletionPercentage,
            height: 8,
            gradient: AppColors.emeraldGradient,
          ),

          const Divider(height: 24),

          // Bookmarks Summary Row
          InkWell(
            onTap: () => context.go('/learning'),
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.bookmark_rounded,
                    color: Color(0xFFF59E0B),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.progressBookmarksLabel,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                    ),
                    child: Text(
                      l10n.progressBookmarksSaved(summary.totalBookmarks),
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFFD97706),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestExamCard(
    BuildContext context,
    StudentLearningSummary summary,
  ) {
    final l10n = context.l10n;
    final latest = summary.latestExamAttempt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assignment_turned_in_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.progressLatestExamTitle,
                  style: AppTextStyles.h3,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/exam-history'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.progressViewAllExams,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.progressExamSummaryCount(summary.totalExamsCount),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          if (latest == null)
            Text(
              l10n.progressNoExamsYet,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else ...[
            Builder(
              builder: (context) {
                final Color statusColor = latest.requiresReview
                    ? AppColors.warning
                    : (latest.isPassed ? AppColors.success : AppColors.error);
                final String statusLabel = latest.requiresReview
                    ? l10n.examResultStatusPending
                    : (latest.isPassed
                          ? l10n.examResultStatusPassed
                          : l10n.examResultStatusFailed);
                final formattedDate = DateFormat(
                  'dd.MM.yyyy, HH:mm',
                ).format(latest.dateTime.toLocal());

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.learningClassLabel(latest.selectedClasses.join(', '))} · $formattedDate',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              latest.requiresReview
                                  ? statusLabel
                                  : '${latest.scorePercentage.toStringAsFixed(0)}% · ${l10n.examHistoryPointsOf(latest.pointsScored, latest.maxPoints ?? latest.totalQuestions)}',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusPill,
                          ),
                        ),
                        child: Text(
                          statusLabel,
                          style: AppTextStyles.caption.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection(
    BuildContext context,
    WidgetRef ref,
    StudentLearningSummary summary,
    Map<String, PracticeQuestionOutcome> practiceOutcomes,
  ) {
    final l10n = context.l10n;
    final currentLanguage = ref.watch(languagePreferenceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.progressRecentActivityTitle, style: AppTextStyles.h3),
        const SizedBox(height: AppConstants.spacingSm),

        if (summary.recentlyViewedQuestions.isEmpty)
          AppCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingBase,
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.history_toggle_off_rounded,
                      size: 40,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.progressEmptyRecentTitle,
                      style: AppTextStyles.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.progressEmptyRecentSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: summary.recentlyViewedQuestions.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppConstants.spacingSm),
            itemBuilder: (context, index) {
              final item = summary.recentlyViewedQuestions[index];
              final outcome = practiceOutcomes[item.questionId];

              return AppCard(
                onTap: item.questionNumber != null
                    ? () {
                        context.push(
                          '/learning/question/${item.questionNumber}?id=${item.questionId}',
                          extra: item.questionId,
                        );
                      }
                    : null,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                      ),
                      child: Text(
                        item.moduleCode,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.questionTitle(item.questionNumber ?? 0),
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (item.topic != null && item.topic!.isNotEmpty)
                            Text(
                              TopicLocalizationResolver.resolveTopicName(
                                item.topic,
                                language: currentLanguage,
                              ),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    if (outcome != null) ...[
                      const SizedBox(width: 6),
                      _buildOutcomeBadge(context, outcome.isCorrect),
                    ],
                    const SizedBox(width: 6),
                    _buildLiveStatusBadge(context, item.studyStatus),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildOutcomeBadge(BuildContext context, bool isCorrect) {
    final l10n = context.l10n;
    final bg = isCorrect ? AppColors.box3Background : AppColors.logoutBackground;
    final fg = isCorrect ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: Text(
        isCorrect
            ? l10n.progressStatusCorrectBadge
            : l10n.progressStatusIncorrectBadge,
        style: AppTextStyles.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildLiveStatusBadge(BuildContext context, StudyStatus status) {
    final l10n = context.l10n;
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case StudyStatus.reviewed:
        bg = AppColors.box3Background;
        fg = AppColors.success;
        label = l10n.learningStatusReviewed;
        break;
      case StudyStatus.inProgress:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = l10n.learningStatusInProgress;
        break;
      case StudyStatus.viewed:
        bg = AppColors.primarySubtle;
        fg = AppColors.primary;
        label = l10n.learningStatusViewed;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }

  // ===========================================================================
  // DEMO MODE LEARNING ANALYTICS VIEW
  // ===========================================================================

  Widget _buildDemoModeScaffold(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progressAsync = ref.watch(learningProgressProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(learningProgressProvider.notifier).refresh(),
          child: progressAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: AppConstants.spacingBase),
                    Text(l10n.progressFailedDemoLoad, style: AppTextStyles.h3),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppConstants.spacingBase),
                    AppButton(
                      label: l10n.commonRetry,
                      isFullWidth: false,
                      onPressed: () =>
                          ref.invalidate(learningProgressProvider),
                    ),
                  ],
                ),
              ),
            ),
            data: (progress) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingSm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.analytics_outlined,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.progressDemoBadge,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    Text(l10n.progressTitle, style: AppTextStyles.h1),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      l10n.progressDemoSubtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingBase),

                    _buildOverallProgressCard(context, progress),
                    const SizedBox(height: AppConstants.spacingBase),

                    SubjectDistributionChart(progress: progress),
                    const SizedBox(height: AppConstants.spacingLg),

                    Text(l10n.progressDemoPerTopic, style: AppTextStyles.h3),
                    const SizedBox(height: AppConstants.spacingSm),

                    if (progress.topicsProgress.isEmpty)
                      AppCard(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppConstants.spacingBase,
                            ),
                            child: Text(
                              l10n.progressDemoNoTopicAnalytics,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      ...progress.topicsProgress.map(
                        (topic) => TopicProgressCard(
                          topic: topic,
                          onTap: () => context.go('/learning'),
                        ),
                      ),

                    const SizedBox(height: AppConstants.spacingXl),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOverallProgressCard(
    BuildContext context,
    LearningProgress progress,
  ) {
    final l10n = context.l10n;
    final hasAnyAnswered = progress.totalQuestionsAnswered > 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.progressDemoOverallStats,
                  style: AppTextStyles.h3,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingBase),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.progressDemoQuestionsStudied,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.totalQuestionsAnswered}',
                        style: AppTextStyles.h1.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.progressDemoQuestionsAnswered,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.progressDemoLevel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            progress.currentLearningLevelIcon,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              progress.currentLearningLevel,
                              style: AppTextStyles.h2.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.progressDemoMilestoneRank,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!hasAnyAnswered) ...[
            const SizedBox(height: AppConstants.spacingBase),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                l10n.progressDemoReadyToBegin,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveTopicsBreakdownSection extends ConsumerStatefulWidget {
  const _LiveTopicsBreakdownSection({required this.summary});

  final StudentLearningSummary summary;

  @override
  ConsumerState<_LiveTopicsBreakdownSection> createState() =>
      _LiveTopicsBreakdownSectionState();
}

class _LiveTopicsBreakdownSectionState
    extends ConsumerState<_LiveTopicsBreakdownSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final topics = widget.summary.topicBreakdowns;
    final visible = _showAll || topics.length <= 6
        ? topics
        : topics.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.progressTopicsCompletionTitle,
                style: AppTextStyles.h3,
              ),
            ),
            if (widget.summary.totalTopicsCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  l10n.progressCompletedTopicsSummary(
                    widget.summary.completedTopicsCount,
                    widget.summary.totalTopicsCount,
                  ),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingSm),
        if (topics.isEmpty)
          AppCard(
            child: Text(
              l10n.progressNoTopicsLive,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          )
        else ...[
          ...visible.map((topic) {
            return AppCard(
              margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
              onTap: () => context.go('/learning'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          topic.moduleCode,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          TopicLocalizationResolver.resolveTopicName(
                            topic.topicName,
                            language: currentLanguage,
                          ),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (topic.isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.box3Background,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                          ),
                          child: Text(
                            l10n.progressTopicCompletedBadge,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        )
                      else
                        Text(
                          '${topic.reviewedQuestions} / ${topic.totalQuestions}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AnimatedLinearBar(
                    value: topic.completionRatio,
                    height: 6.5,
                    gradient: topic.isCompleted
                        ? AppColors.emeraldGradient
                        : AppColors.primaryActionGradient,
                  ),
                ],
              ),
            );
          }),
          if (topics.length > 6)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _showAll = !_showAll;
                  });
                },
                child: Text(
                  _showAll
                      ? l10n.commonClose
                      : '${l10n.dashboardProgressViewDetails} (${topics.length})',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
