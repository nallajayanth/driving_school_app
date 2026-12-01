import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../data/backend_exam_repository.dart';
import '../domain/exam_attempt.dart';
import 'exam_providers.dart';

/// Screen displaying historical preliminary examination attempts and score progression.
class ExamHistoryScreen extends ConsumerWidget {
  const ExamHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(examHistoryProvider);
    final totalCountAsync = ref.watch(totalExamsCountProvider);
    final isDemoMode = ref.watch(isDemoModeProvider);
    final repo = ref.watch(examRepositoryProvider);
    final isLiveMode = !isDemoMode && repo is BackendExamRepository;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.examHistoryTitle, style: AppTextStyles.h3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
      ),
      body: SafeArea(
        child: historyAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingBase),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppConstants.spacingBase),
                  Text(
                    l10n.examHistoryFailedLoad(err.toString()),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.spacingBase),
                  AppButton(
                    label: l10n.commonRetry,
                    isFullWidth: false,
                    onPressed: () {
                      ref.invalidate(examHistoryProvider);
                      ref.invalidate(totalExamsCountProvider);
                    },
                  ),
                ],
              ),
            ),
          ),
          data: (attempts) {
            return SingleChildScrollView(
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
                      color: isLiveMode
                          ? AppColors.box3Background
                          : AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSm,
                      ),
                      border: Border.all(
                        color: isLiveMode
                            ? AppColors.success.withValues(alpha: 0.4)
                            : AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.insights_rounded,
                          size: 14,
                          color: isLiveMode
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isLiveMode
                                ? l10n.examHistoryLiveBadge
                                : l10n.examHistoryMockBadge,
                            style: AppTextStyles.caption.copyWith(
                              color: isLiveMode
                                  ? AppColors.success
                                  : AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingBase),

                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.examHistoryHeader,
                                    style: AppTextStyles.h2,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.examHistoryTotalTaken(
                                      totalCountAsync.asData?.value ??
                                          attempts.length,
                                    ),
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingBase),
                        AppButton(
                          label: l10n.examHistoryStartNew,
                          icon: const Icon(Icons.add_rounded, size: 20),
                          onPressed: () => context.go('/preliminary-check'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingLg),

                  if (attempts.isNotEmpty) ...[
                    Text(l10n.examHistoryTrendTitle, style: AppTextStyles.h3),
                    const SizedBox(height: AppConstants.spacingSm),
                    _buildPerformanceChartCard(context, attempts),
                    const SizedBox(height: AppConstants.spacingLg),
                  ],

                  Text(l10n.examHistorySectionTitle, style: AppTextStyles.h3),
                  const SizedBox(height: AppConstants.spacingSm),

                  if (attempts.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...attempts.map(
                      (attempt) => _buildAttemptCard(context, attempt),
                    ),

                  const SizedBox(height: AppConstants.spacingXl),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPerformanceChartCard(
    BuildContext context,
    List<ExamAttempt> attempts,
  ) {
    final l10n = context.l10n;
    final chronologicalAttempts = attempts.reversed.toList();
    final spots = <FlSpot>[];

    for (int i = 0; i < chronologicalAttempts.length; i++) {
      spots.add(FlSpot(i.toDouble(), chronologicalAttempts[i].scorePercentage));
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.examHistoryScoreProgression,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.examHistoryTarget,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingBase),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                minX: 0,
                maxX: spots.length > 1 ? (spots.length - 1).toDouble() : 1.0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: AppColors.border, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      interval: 25,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 &&
                            index < chronologicalAttempts.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '#${index + 1}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.1),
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

  Widget _buildAttemptCard(BuildContext context, ExamAttempt attempt) {
    final l10n = context.l10n;
    final dateFormat = DateFormat('dd.MM.yyyy, HH:mm');
    final formattedDate = dateFormat.format(attempt.dateTime);
    final requiresReview = attempt.requiresReview;
    final isPassed = attempt.isPassed;
    final Color statusColor;
    if (requiresReview) {
      statusColor = AppColors.warning;
    } else if (isPassed) {
      statusColor = AppColors.success;
    } else {
      statusColor = AppColors.error;
    }

    final statusText = requiresReview
        ? l10n.examResultStatusPending
        : (isPassed
              ? l10n.examResultStatusPassed
              : l10n.examResultStatusFailed);

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    l10n.learningClassLabel(attempt.selectedClasses.join(', ')),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Text(
                formattedDate,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      requiresReview
                          ? l10n.examResultStatusPending
                          : '${attempt.scorePercentage.toStringAsFixed(0)}% (${attempt.pointsScored}/${attempt.maxPoints ?? attempt.totalQuestions})',
                      style: AppTextStyles.h2.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.examHistoryPointsOf(
                        attempt.pointsScored,
                        attempt.maxPoints ?? attempt.totalQuestions,
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.assignment_late_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: AppConstants.spacingBase),
              Text(l10n.examHistoryEmptyTitle, style: AppTextStyles.h3),
              const SizedBox(height: AppConstants.spacingXs),
              Text(
                l10n.examHistoryEmptySubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingBase),
              AppButton(
                label: l10n.examHistoryTakeFirst,
                isFullWidth: false,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                onPressed: () => context.go('/preliminary-check'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
