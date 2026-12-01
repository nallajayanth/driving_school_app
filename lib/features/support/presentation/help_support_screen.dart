import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';

/// Screen providing learners with Austrian theory exam guidelines and verified
/// support desk contacts.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.helpTitle),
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
            // Support Contact Desk Card
            AppCard(
              padding: const EdgeInsets.all(AppConstants.spacingBase),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySubtle,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSm,
                          ),
                        ),
                        child: const Icon(
                          Icons.headset_mic_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.helpDeskTitle,
                              style: AppTextStyles.h3.copyWith(fontSize: 16),
                            ),
                            Text(
                              l10n.helpDeskSubtitle,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  const Divider(height: 1),
                  const SizedBox(height: AppConstants.spacingMd),
                  _buildContactItem(
                    label: l10n.helpContactEmailLabel,
                    value: 'info@arishnaiotsolutions.com',
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 8),
                  _buildContactItem(
                    label: l10n.helpContactDeveloperLabel,
                    value: 'Arshina IoT Solutions',
                    icon: Icons.business_outlined,
                  ),
                  const SizedBox(height: 8),
                  _buildContactItem(
                    label: l10n.helpContactResponseLabel,
                    value: l10n.helpContactResponseValue,
                    icon: Icons.schedule_outlined,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Austrian Driving Exam Guidelines
            Text(
              l10n.helpExamRulesTitle,
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppConstants.spacingSm),

            AppCard(
              backgroundColor: AppColors.surfaceVariant.withValues(alpha: 0.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.school_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.helpExamRulesHeader,
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.helpExamRulesBody,
                    style: AppTextStyles.caption.copyWith(
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            // Quick Links to Legal
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => context.push('/legal/privacy'),
                  child: Text(l10n.helpLinkPrivacy),
                ),
                const Text('•', style: TextStyle(color: AppColors.textSecondary)),
                TextButton(
                  onPressed: () => context.push('/legal/terms'),
                  child: Text(l10n.helpLinkTerms),
                ),
              ],
            ),

            const SizedBox(height: AppConstants.spacingBase),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
