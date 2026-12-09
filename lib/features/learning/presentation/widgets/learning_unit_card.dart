import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../../l10n/l10n_extension.dart';
import '../../../localization/presentation/language_providers.dart';
import '../../domain/learning_unit.dart';
import '../../domain/topic_localization_resolver.dart';

/// Flagship Topic / Learning Unit Mastery Card.
/// Features contextual vector iconography, mini circular readiness ring,
/// dual-layer started/mastered progress bar, and crisp Leitner telemetry pills.
class LearningUnitCard extends ConsumerWidget {
  const LearningUnitCard({
    super.key,
    required this.unit,
    this.onTap,
    this.showCategoryHeader = true,
  });

  final LearningUnit unit;
  final VoidCallback? onTap;
  final bool showCategoryHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final localizedCategory = TopicLocalizationResolver.resolveCategory(
      unit.categoryName,
      topicId: unit.topicId,
      language: currentLanguage,
    );
    final localizedTitle = TopicLocalizationResolver.resolveSubTopic(
      unit.title,
      topicId: unit.topicId,
      fallbackTopic: unit.categoryName,
      language: currentLanguage,
    );

    final progressFraction = unit.totalQuestions > 0
        ? (unit.examReadyCount / unit.totalQuestions).clamp(0.0, 1.0)
        : 0.0;
    final touchedCount = unit.box1Count + unit.box2Count + unit.box3Count;
    final touchedFraction = unit.totalQuestions > 0
        ? (touchedCount / unit.totalQuestions).clamp(0.0, 1.0)
        : 0.0;

    final accentColor = _resolveAccentColor(
      progressFraction: progressFraction,
      hasActivity: touchedCount > 0,
    );
    final topicIcon = _resolveTopicIcon(unit.topicId, unit.categoryName);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCategoryHeader) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: AppConstants.spacingSm),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5.5),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryActionGradient,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.folder_copy_rounded,
                    size: 13.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    localizedCategory,
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.22),
                          AppColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        TactileScaleTap(
          onTap: onTap,
          pressedScale: 0.98,
          enableHaptics: true,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: touchedCount > 0
                    ? accentColor.withValues(alpha: 0.28)
                    : AppColors.border,
                width: 1,
              ),
              boxShadow: [
                const BoxShadow(
                  color: Color.fromRGBO(15, 23, 42, 0.05),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
                if (touchedCount > 0)
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      // Crisp left status bar accent
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 4.5,
                          decoration: BoxDecoration(
                            gradient: progressFraction >= 0.6
                                ? AppColors.emeraldGradient
                                : AppColors.primaryActionGradient,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 13, 13, 13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row: Topic icon badge + Title & ratio + Mini readiness ring
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accentColor.withValues(alpha: 0.16),
                                        accentColor.withValues(alpha: 0.07),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: accentColor.withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: Icon(
                                    topicIcon,
                                    color: accentColor,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localizedTitle,
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                          fontSize: 14.2,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7.5,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.radiusPill,
                                          ),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          context.l10n.learningExamReadyBadge(
                                            unit.examReadyCount,
                                            unit.totalQuestions,
                                          ),
                                          style: AppTextStyles.label.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                            fontSize: 10.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AnimatedReadinessRing(
                                  progress: progressFraction > 0
                                      ? progressFraction
                                      : (touchedFraction * 0.25),
                                  centerLabel:
                                      '${unit.readinessPercentage.toInt()}%',
                                  size: 40,
                                  strokeWidth: 4,
                                  trackColor: AppColors.border.withValues(
                                    alpha: 0.55,
                                  ),
                                  arcStartColor: progressFraction > 0
                                      ? AppColors.primary
                                      : const Color(0xFF38BDF8),
                                  arcEndColor: progressFraction >= 0.6
                                      ? AppColors.success
                                      : AppColors.primaryLight,
                                  centerTextColor: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 11),

                            // Dual-layer animated progress bar: soft sky started track + mastery fill
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Stack(
                                children: [
                                  Container(
                                    height: 7,
                                    width: double.infinity,
                                    color: AppColors.surfaceVariant,
                                  ),
                                  if (touchedFraction > progressFraction)
                                    FractionallySizedBox(
                                      widthFactor: touchedFraction.clamp(
                                        0.03,
                                        1.0,
                                      ),
                                      child: Container(
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                            0xFF38BDF8,
                                          ).withValues(alpha: 0.35),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                    ),
                                  AnimatedLinearBar(
                                    value: progressFraction,
                                    height: 7,
                                    trackColor: Colors.transparent,
                                    gradient: progressFraction >= 0.6
                                        ? AppColors.emeraldGradient
                                        : AppColors.primaryActionGradient,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 11),

                            // Bottom Row: Crisp Vector Counters + Phase Badge
                            _buildCountersAndPhaseRow(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCountersAndPhaseRow(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 290;

        final counters = Wrap(
          spacing: 5,
          runSpacing: 4,
          children: [
            _buildVectorCounter(
              icon: Icons.layers_outlined,
              count: unit.box0Count,
              color: AppColors.textSecondary,
              bgColor: AppColors.surfaceVariant,
              isHighlighted: false,
            ),
            _buildVectorCounter(
              icon: Icons.bolt_rounded,
              count: unit.box1Count,
              color: AppColors.primary,
              bgColor: AppColors.primarySubtle,
              isHighlighted: unit.box1Count > 0,
            ),
            _buildVectorCounter(
              icon: Icons.trending_up_rounded,
              count: unit.box2Count,
              color: const Color(0xFFD97706),
              bgColor: const Color(0xFFFEF3C7),
              isHighlighted: unit.box2Count > 0,
            ),
            _buildVectorCounter(
              icon: Icons.verified_rounded,
              count: unit.box3Count,
              color: AppColors.success,
              bgColor: AppColors.box3Background,
              isHighlighted: unit.box3Count > 0,
            ),
          ],
        );

        final l10n = context.l10n;
        final phaseText = switch (unit.phaseLabel) {
          'Start-up phase' => l10n.learningPhaseStartUp,
          'In progress' => l10n.learningPhaseInProgress,
          'Nearly ready' => l10n.learningPhaseNearlyReady,
          'Exam-ready' => l10n.learningPhaseExamReady,
          _ => unit.phaseLabel,
        };

        final (Color phaseColor, Color phaseBg, IconData phaseVectorIcon) =
            switch (unit.phaseLabel) {
              'Exam-ready' => (
                AppColors.success,
                AppColors.box3Background,
                Icons.emoji_events_rounded,
              ),
              'Nearly ready' => (
                AppColors.accentTeal,
                const Color(0xFFCCFBF1),
                Icons.rocket_launch_rounded,
              ),
              'In progress' => (
                AppColors.primary,
                AppColors.primarySubtle,
                Icons.auto_graph_rounded,
              ),
              _ => (
                AppColors.textSecondary,
                AppColors.surfaceVariant,
                Icons.flag_rounded,
              ),
            };

        final phase = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          decoration: BoxDecoration(
            color: phaseBg,
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            border: Border.all(
              color: phaseColor.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(phaseVectorIcon, size: 12, color: phaseColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '${unit.readinessPercentage.toInt()}% · $phaseText',
                  style: AppTextStyles.label.copyWith(
                    color: phaseColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [counters, const SizedBox(height: 6), phase],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            counters,
            const SizedBox(width: 6),
            Flexible(child: phase),
          ],
        );
      },
    );
  }

  Widget _buildVectorCounter({
    required IconData icon,
    required int count,
    required Color color,
    required Color bgColor,
    required bool isHighlighted,
  }) {
    final activeBg = isHighlighted ? bgColor : AppColors.surfaceVariant;
    final activeFg = isHighlighted ? color : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 3),
      decoration: BoxDecoration(
        color: activeBg,
        borderRadius: BorderRadius.circular(7),
        border: isHighlighted
            ? Border.all(color: color.withValues(alpha: 0.30))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: activeFg),
          const SizedBox(width: 3),
          Text(
            '$count',
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w800,
              color: isHighlighted ? color : AppColors.textPrimary,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  Color _resolveAccentColor({
    required double progressFraction,
    required bool hasActivity,
  }) {
    if (progressFraction >= 0.6) return AppColors.success;
    if (hasActivity) return AppColors.primary;
    return AppColors.accentIndigo;
  }

  IconData _resolveTopicIcon(int? topicId, String categoryName) {
    final lower = categoryName.toLowerCase();
    if (topicId != null) {
      if (topicId == 1) return Icons.warning_amber_rounded;
      if (topicId == 2) return Icons.block_rounded;
      if (topicId == 3) return Icons.turn_right_rounded;
      if (topicId == 4) return Icons.info_outline_rounded;
      if (topicId == 5 || topicId == 6) return Icons.alt_route_rounded;
      if (topicId == 10 || topicId == 11) return Icons.speed_rounded;
      if (topicId == 13) return Icons.compare_arrows_rounded;
    }
    if (lower.contains('verkehr') || lower.contains('sign')) {
      return Icons.traffic_rounded;
    }
    if (lower.contains('geschwindigkeit') || lower.contains('speed')) {
      return Icons.speed_rounded;
    }
    if (lower.contains('eisenbahn') || lower.contains('rail')) {
      return Icons.train_rounded;
    }
    if (lower.contains('beförderung') || lower.contains('ladung')) {
      return Icons.inventory_2_rounded;
    }
    if (lower.contains('fahrzeug') || lower.contains('vehicle') || lower.contains('tires')) {
      return Icons.directions_car_filled_rounded;
    }
    return Icons.menu_book_rounded;
  }
}
