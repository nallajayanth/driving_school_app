import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ads/ads_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../localization/presentation/language_providers.dart';

/// Screen presenting user-facing application preferences, syllabus summary,
/// and legal information.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final adService = ref.watch(adServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Language
            Text(
              l10n.settingsSectionLanguage,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: const Icon(
                    Icons.translate_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: Text(l10n.profileActionLangTitle),
                subtitle: Text(
                  '${currentLanguage.localizedTitle(l10n)} (${currentLanguage.localizedBadge(l10n)})',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Row(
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
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Section: Application Info
            Text(
              l10n.settingsSectionAppInfo,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildInfoRow(
                    label: l10n.settingsDiagVersionLabel,
                    value: l10n.settingsDiagVersionValue,
                    icon: Icons.verified_outlined,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildInfoRow(
                    label: l10n.settingsDiagCurriculumLabel,
                    value: l10n.settingsDiagCurriculumValue,
                    icon: Icons.menu_book_rounded,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Section: More Info & Legal
            Text(
              l10n.settingsSectionInfoLegal,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.help_outline_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(l10n.profileActionHelpTitle),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () => context.push('/help'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(l10n.profileActionAboutTitle),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () => context.push('/about'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.privacy_tip_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(l10n.profileActionPrivacyTitle),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () => context.push('/legal/privacy'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.gavel_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(l10n.settingsTermsShort),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () => context.push('/legal/terms'),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: adService.privacyOptionsRequired,
                    builder: (context, required, _) {
                      if (!required) return const SizedBox.shrink();
                      return Column(
                        children: [
                          const Divider(height: 1, indent: 56),
                          ListTile(
                            leading: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.primary,
                            ),
                            title: Text(l10n.settingsPrivacyAdChoices),
                            subtitle: Text(
                              l10n.settingsPrivacyAdChoicesSubtitle,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                            onTap: () => adService.showPrivacyOptionsForm(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacing2xl),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(label, style: AppTextStyles.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
