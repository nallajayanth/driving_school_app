import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../exam_history/domain/exam_attempt.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../localization/presentation/language_providers.dart';
import '../../progress/domain/student_learning_summary.dart';
import '../../progress/presentation/progress_providers.dart';

/// Production-ready Profile Screen displaying authentic user details,
/// real verified learning metrics, and navigation actions.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.logout, size: 22),
            const SizedBox(width: 8),
            Text(ctx.l10n.profileLogoutDialogTitle),
          ],
        ),
        content: Text(ctx.l10n.profileLogoutDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctx.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(currentUserProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: Text(
              l10n.profileLogoutButton,
              style: const TextStyle(
                color: AppColors.logout,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserProvider);
    final isDemoMode = ref.watch(isDemoModeProvider);
    final currentLanguage = ref.watch(languagePreferenceProvider);

    final user = userAsync.value;
    final userName = user?.name ?? l10n.commonStudent;
    final userEmail =
        user?.email ?? (isDemoMode ? 'demo@powerdrive.at' : l10n.commonNotSet);

    final summaryAsync = ref.watch(studentLearningSummaryProvider);
    final summary = summaryAsync.value ?? const StudentLearningSummary();

    final examHistoryAsync = ref.watch(examHistoryProvider);
    final examsList = examHistoryAsync.value ?? const <ExamAttempt>[];

    // Compute genuine best exam score from actual attempts
    double? bestScore;
    if (examsList.isNotEmpty) {
      for (final a in examsList) {
        if (bestScore == null || a.scorePercentage > bestScore) {
          bestScore = a.scorePercentage;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editProfileTooltip,
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Identity Card
            AppCard(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              child: Row(
                children: [
                  // Avatar with Initials
                  Container(
                    width: 60,
                    height: 60,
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
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'F',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingBase),

                  // Name, Email, and Cloud Status Badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: AppTextStyles.h2.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userEmail,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDemoMode
                                ? AppColors.surfaceVariant
                                : AppColors.box3Background,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                            border: Border.all(
                              color: isDemoMode
                                  ? AppColors.border
                                  : AppColors.success.withValues(alpha: 0.5),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isDemoMode
                                      ? Icons.offline_bolt_outlined
                                      : Icons.verified_user_rounded,
                                  size: 12,
                                  color: isDemoMode
                                      ? AppColors.textSecondary
                                      : AppColors.success,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isDemoMode
                                      ? l10n.profileDemoModeBadge
                                      : l10n.profileCloudSyncedBadge,
                                  style: AppTextStyles.caption.copyWith(
                                    color: isDemoMode
                                        ? AppColors.textSecondary
                                        : AppColors.success,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingBase),

            // Authentic Learning Overview Section
            Text(
              l10n.profileStatsTitle,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingXs),
            Text(
              l10n.profileStatsSubtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),

            // Learning Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: l10n.profileMetricViewed,
                    value: '${summary.totalStudiedCount}',
                    subtitle: l10n.profileMetricOfQuestions(
                      summary.totalAvailableQuestions,
                    ),
                    icon: Icons.visibility_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: _buildMetricCard(
                    title: l10n.profileMetricReviewed,
                    value: '${summary.reviewedCount}',
                    subtitle: l10n.profileMetricGwBBreakdown(
                      summary.gwReviewedCount,
                      summary.bReviewedCount,
                    ),
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: l10n.profileMetricBookmarked,
                    value: '${summary.totalBookmarks}',
                    subtitle: l10n.profileMetricSavedReview,
                    icon: Icons.bookmark_border_rounded,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: _buildMetricCard(
                    title: l10n.profileMetricPreExams,
                    value: '${examsList.length}',
                    subtitle: bestScore != null
                        ? l10n.profileMetricBestScore(
                            (bestScore > 1 ? bestScore : bestScore * 100)
                                .toStringAsFixed(0),
                          )
                        : l10n.profileMetricNoExams,
                    icon: Icons.assignment_turned_in_outlined,
                    color: AppColors.primaryDark,
                    onTap: examsList.isNotEmpty
                        ? () => context.push('/exam-history')
                        : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Settings & Navigation Actions Section
            Text(
              l10n.profileSettingsSectionTitle,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingMd),

            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildActionRow(
                    icon: Icons.person_outline_rounded,
                    title: l10n.profileActionEditTitle,
                    subtitle: l10n.profileActionEditSubtitle,
                    onTap: () => context.push('/profile/edit'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildActionRow(
                    icon: Icons.translate_rounded,
                    title: l10n.profileActionLangTitle,
                    subtitle:
                        '${currentLanguage.localizedTitle(l10n)} (${currentLanguage.localizedBadge(l10n)})',
                    trailingWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentLanguage.flag,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          currentLanguage.code,
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                    onTap: () => context.push('/settings/language'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildActionRow(
                    icon: Icons.settings_outlined,
                    title: l10n.profileActionSettingsTitle,
                    subtitle: l10n.profileActionSettingsSubtitle,
                    onTap: () => context.push('/settings'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildActionRow(
                    icon: Icons.help_outline_rounded,
                    title: l10n.profileActionHelpTitle,
                    subtitle: l10n.profileActionHelpSubtitle,
                    onTap: () => context.push('/help'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildActionRow(
                    icon: Icons.info_outline_rounded,
                    title: l10n.profileActionAboutTitle,
                    subtitle: l10n.profileActionAboutSubtitle,
                    onTap: () => context.push('/about'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingMd),

            // Legal Documents Card
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildActionRow(
                    icon: Icons.privacy_tip_outlined,
                    title: l10n.profileActionPrivacyTitle,
                    subtitle: l10n.profileActionPrivacySubtitle,
                    onTap: () => context.push('/legal/privacy'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildActionRow(
                    icon: Icons.gavel_rounded,
                    title: l10n.profileActionTermsTitle,
                    subtitle: l10n.profileActionTermsSubtitle,
                    onTap: () => context.push('/legal/terms'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Logout Action Button
            AppButton(
              label: l10n.profileLogoutButton,
              icon: const Icon(Icons.logout_rounded, size: 18),
              isFullWidth: true,
              variant: AppButtonVariant.danger,
              onPressed: () => _showLogoutDialog(context, ref),
            ),

            const SizedBox(height: AppConstants.spacingXl),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 23, 42, 0.03),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 20, color: color),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              value,
              style: AppTextStyles.h2.copyWith(
                fontSize: 22,
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailingWidget,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      trailing: trailingWidget ??
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
