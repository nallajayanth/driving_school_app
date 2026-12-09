import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../../exam_history/domain/exam_attempt.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/domain/question.dart';
import '../../learning/domain/question_localization_resolver.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../localization/data/on_device_translation_service.dart';
import '../../localization/domain/app_language.dart';
import '../../localization/presentation/language_providers.dart';
import '../../localization/presentation/translation_providers.dart';

/// Screen displaying the results of a completed preliminary examination session,
/// including an interactive breakdown of any mistakes or unanswered questions.
class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({super.key, required this.attempt});

  final ExamAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final hasProviderScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
            null ||
        context.findAncestorWidgetOfExactType<ProviderScope>() != null;

    if (!hasProviderScope) {
      return _ExamResultBody(attempt: attempt, sessionQuestions: const []);
    }

    return Consumer(
      builder: (context, ref, _) {
        final sessionQuestions = ref.watch(
          examSessionProvider.select((s) => s.questions),
        );
        return _ExamResultBody(
          attempt: attempt,
          sessionQuestions: sessionQuestions,
        );
      },
    );
  }
}

class _ExamResultBody extends StatelessWidget {
  const _ExamResultBody({
    required this.attempt,
    required this.sessionQuestions,
  });

  final ExamAttempt attempt;
  final List<Question> sessionQuestions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final requiresReview =
        attempt.status == 'requires_review' ||
        (attempt.requiresReview && attempt.status != 'completed');
    final isPass = attempt.isPassed;
    final Color statusColor;
    if (requiresReview) {
      statusColor = AppColors.warning;
    } else if (isPass) {
      statusColor = AppColors.success;
    } else {
      statusColor = AppColors.error;
    }

    final statusText = requiresReview
        ? l10n.examResultStatusPending
        : (isPass
              ? l10n.examResultStatusPassed
              : l10n.examResultStatusFailed);

    final mistakes = attempt.questionResponses
        .where((outcome) => !outcome.isCorrect && !outcome.isUnresolved)
        .toList();

    final Map<String, Question> questionById = {
      for (final q in sessionQuestions) q.id: q,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/preliminary-check');
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.examResultTitle, style: AppTextStyles.h3),
          actions: [
            IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: l10n.closeResultTooltip,
              onPressed: () => context.go('/dashboard'),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppConstants.spacingSm),

                // Result Badge / Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: statusColor, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: isPass
                        ? Image.asset(
                            'assets/images/app_logo.png',
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.emoji_events_rounded,
                              size: 44,
                              color: statusColor,
                            ),
                          )
                        : Icon(
                            Icons.assignment_turned_in_rounded,
                            size: 44,
                            color: statusColor,
                          ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingBase),

                // Main headline
                Text(
                  l10n.examResultCompletedHeadline,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1,
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  l10n.examResultSummarySubtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (attempt.autoSubmitted) ...[
                  const SizedBox(height: AppConstants.spacingSm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_off_outlined,
                          size: 15,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.examAutoSubmittedBadge,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppConstants.spacingBase),

                // Assessment disclaimer banner
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingBase),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Expanded(
                        child: Text(
                          l10n.examResultDisclaimer,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingBase),

                // Performance Score Card
                StaggeredEntrance(
                  index: 0,
                  child: AppCard(
                    child: Column(
                      children: [
                        Text(
                          l10n.examResultScoreLabel,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingMd),
                        if (requiresReview)
                          Text(
                            l10n.examResultPendingReview,
                            style: AppTextStyles.h1.copyWith(
                              fontSize: 32,
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        else
                          AnimatedReadinessRing(
                            progress: (attempt.scorePercentage / 100.0).clamp(
                              0.0,
                              1.0,
                            ),
                            centerLabel:
                                '${attempt.scorePercentage.toStringAsFixed(0)}%',
                            size: 112,
                            strokeWidth: 9.5,
                            trackColor: statusColor.withValues(alpha: 0.14),
                            arcStartColor: statusColor,
                            arcEndColor: isPass
                                ? AppColors.accentTeal
                                : const Color(0xFFF97316),
                            centerTextColor: statusColor,
                          ),
                        const SizedBox(height: AppConstants.spacingSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Text(
                            statusText,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingBase),
                        const Divider(height: 1),
                        const SizedBox(height: AppConstants.spacingBase),

                        // Metrics row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMetricItem(
                            label: l10n.examResultCorrect,
                            value:
                                '${attempt.correctQuestions ?? attempt.pointsScored}',
                            color: AppColors.success,
                          ),
                          _buildMetricDivider(),
                          _buildMetricItem(
                            label: l10n.examResultTotalQuestions,
                            value: '${attempt.totalQuestions}',
                            color: AppColors.textPrimary,
                          ),
                          _buildMetricDivider(),
                          _buildMetricItem(
                            label: l10n.examResultClasses,
                            value: attempt.selectedClasses.join(', '),
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ),

                // Mistakes / Skipped Questions Breakdown
                if (attempt.questionResponses.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingLg),
                  if (mistakes.isEmpty)
                    AppCard(
                      backgroundColor: AppColors.success.withValues(
                        alpha: 0.06,
                      ),
                      borderColor: AppColors.success.withValues(alpha: 0.3),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.success,
                            size: 28,
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.examNoMistakesTitle,
                                  style: AppTextStyles.h3.copyWith(
                                    color: AppColors.success,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.examNoMistakesSubtitle,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.examMistakesSectionTitle(mistakes.length),
                        style: AppTextStyles.h3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.examMistakesSubtitle,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    ...mistakes.map(
                      (outcome) => _MistakeReviewCard(
                        outcome: outcome,
                        question: questionById[outcome.questionId],
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: AppConstants.spacingLg),

                AppButton(
                  label: l10n.examResultReturnDashboard,
                  variant: AppButtonVariant.primary,
                  icon: const Icon(Icons.dashboard_rounded, size: 20),
                  onPressed: () => context.go('/dashboard'),
                ),
                const SizedBox(height: AppConstants.spacingSm),

                AppButton(
                  label: l10n.examResultViewHistory,
                  variant: AppButtonVariant.secondary,
                  icon: const Icon(Icons.history_rounded, size: 20),
                  onPressed: () => context.push('/exam-history'),
                ),
                const SizedBox(height: AppConstants.spacingSm),

                AppButton(
                  label: l10n.examResultStartAnother,
                  variant: AppButtonVariant.outline,
                  icon: const Icon(Icons.replay_rounded, size: 20),
                  onPressed: () => context.go('/preliminary-check'),
                ),

                const SizedBox(height: AppConstants.spacingXl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.h2.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildMetricDivider() {
    return Container(width: 1, height: 32, color: AppColors.border);
  }
}

class _MistakeReviewCard extends ConsumerStatefulWidget {
  const _MistakeReviewCard({
    required this.outcome,
    required this.question,
  });

  final ExamQuestionOutcome outcome;
  final Question? question;

  @override
  ConsumerState<_MistakeReviewCard> createState() => _MistakeReviewCardState();
}

class _MistakeReviewCardState extends ConsumerState<_MistakeReviewCard> {
  bool _loadingAnswer = false;
  List<String>? _correctOptionIds;
  String? _answerError;

  Future<void> _loadCorrectAnswer() async {
    if (_loadingAnswer || _correctOptionIds != null) return;
    final question = widget.question;

    // Demo mode questions already contain local correctness flags.
    if (question != null) {
      final localCorrect = question.options
          .where((o) => o.isCorrect == true)
          .map((o) => o.id)
          .toList();
      if (localCorrect.isNotEmpty) {
        setState(() {
          _correctOptionIds = localCorrect;
          _answerError = null;
        });
        return;
      }
    }

    setState(() {
      _loadingAnswer = true;
      _answerError = null;
    });

    try {
      final res = await ref
          .read(answerCheckingRepositoryProvider)
          .checkQuestionAnswer(
            questionId: widget.outcome.questionId,
            selectedOptionIds: widget.outcome.selectedOptionIds,
          );
      if (!mounted) return;
      setState(() {
        _correctOptionIds = res.correctOptionIds;
        _loadingAnswer = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingAnswer = false;
        _answerError = context.l10n.examCorrectAnswerUnavailable;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final question = widget.question;
    final outcome = widget.outcome;
    final isUnanswered = outcome.selectedOptionIds.isEmpty;

    final currentLanguage = ref.watch(languagePreferenceProvider);
    final hasOfficialEnglish = question != null &&
        QuestionLocalizationResolver.hasGenuineEnglishTranslation(question);
    final translationAsync = (question != null &&
            currentLanguage == AppLanguage.english &&
            !hasOfficialEnglish)
        ? ref.watch(questionDynamicTranslationProvider(question))
        : const AsyncValue<QuestionTranslationBundle?>.data(null);
    final translationBundle = translationAsync.asData?.value;

    final questionTitleText = question == null
        ? outcome.questionId
        : QuestionLocalizationResolver.resolveQuestion(
            question: question,
            language: currentLanguage,
            dynamicTranslatedText: translationBundle?.questionText,
          ).questionText;

    String resolveOptionText(QuestionAnswerOption opt) {
      return QuestionLocalizationResolver.resolveOption(
        option: opt,
        language: currentLanguage,
        dynamicTranslatedText: translationBundle?.options[opt.id],
      ).text;
    }

    final selectedTexts = <String>[];
    if (!isUnanswered && question != null) {
      for (final chosenId in outcome.selectedOptionIds) {
        final match = question.options
            .where((o) => o.id == chosenId)
            .firstOrNull;
        selectedTexts.add(match != null ? resolveOptionText(match) : chosenId);
      }
    } else if (!isUnanswered) {
      selectedTexts.addAll(outcome.selectedOptionIds);
    }

    final correctTexts = <String>[];
    if (_correctOptionIds != null && question != null) {
      for (final correctId in _correctOptionIds!) {
        final match = question.options
            .where((o) => o.id == correctId)
            .firstOrNull;
        correctTexts.add(match != null ? resolveOptionText(match) : correctId);
      }
    } else if (_correctOptionIds != null) {
      correctTexts.addAll(_correctOptionIds!);
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      borderColor: AppColors.error.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Text(
                  question != null
                      ? '#${question.questionNumber}'
                      : outcome.questionId,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isUnanswered ? AppColors.warning : AppColors.error)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Text(
                  isUnanswered
                      ? l10n.examOutcomeUnansweredBadge
                      : l10n.examOutcomeIncorrectBadge,
                  style: AppTextStyles.caption.copyWith(
                    color: isUnanswered ? AppColors.warning : AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              if (outcome.maxPoints > 0)
                Text(
                  '${outcome.awardedPoints}/${outcome.maxPoints} pts',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            questionTitleText,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingSm),
            decoration: BoxDecoration(
              color: AppColors.logoutBackground,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.examYourAnswerLabel}:',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isUnanswered
                      ? l10n.examNoOptionSelected
                      : selectedTexts.join(' · '),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (_correctOptionIds != null) ...[
            const SizedBox(height: AppConstants.spacingSm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.examCorrectAnswerHeading}:',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...correctTexts.map(
                    (text) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              text,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_answerError != null) ...[
            const SizedBox(height: AppConstants.spacingXs),
            Text(
              _answerError!,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppConstants.spacingSm),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (_correctOptionIds == null)
                OutlinedButton.icon(
                  onPressed: _loadingAnswer ? null : _loadCorrectAnswer,
                  icon: _loadingAnswer
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.visibility_outlined, size: 16),
                  label: Text(
                    _loadingAnswer
                        ? l10n.examLoadingCorrectAnswer
                        : l10n.examCheckCorrectAnswer,
                  ),
                ),
              if (question != null)
                TextButton.icon(
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      router.push(
                        '/learning/question/${question.questionNumber}?id=${question.id}',
                        extra: question,
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(l10n.examOpenQuestionDetail),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
