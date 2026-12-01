import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/language_selector_pill.dart';
import '../../../l10n/l10n_extension.dart';
import '../../exam_history/domain/exam_attempt.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/domain/question.dart';
import '../../learning/domain/question_localization_resolver.dart';
import '../../learning/presentation/widgets/question_media_image.dart';
import '../../localization/data/on_device_translation_service.dart';
import '../../localization/domain/app_language.dart';
import '../../localization/presentation/language_providers.dart';
import '../../localization/presentation/translation_providers.dart';
import 'exam_result_screen.dart';

/// Screen managing active timed preliminary examination question answering and navigation.
class ExamSessionScreen extends ConsumerStatefulWidget {
  const ExamSessionScreen({super.key});

  @override
  ConsumerState<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends ConsumerState<ExamSessionScreen> {
  void _navigateToResults(ExamAttempt attempt) {
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go('/exam-result', extra: attempt);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExamResultScreen(attempt: attempt),
      ),
    );
  }

  String _formatCountdown(int totalSeconds) {
    final safeSeconds = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safeSeconds ~/ 60;
    final seconds = safeSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  Future<bool> _confirmExit(BuildContext context) async {
    final l10n = context.l10n;
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.examExitDialogTitle, style: AppTextStyles.h3),
        content: Text(
          l10n.examExitDialogMessage,
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.examContinueButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.logout,
              foregroundColor: AppColors.textInverse,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.examExitButton),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  Future<void> _showFinishConfirmationDialog(
    BuildContext context,
    ExamSessionState session,
  ) async {
    final l10n = context.l10n;
    final unanswered = session.totalQuestions - session.answeredCount;
    final message = unanswered > 0
        ? l10n.examFinishDialogUnanswered(
            session.answeredCount,
            session.totalQuestions,
            unanswered,
          )
        : l10n.examFinishDialogAllAnswered(session.totalQuestions);

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.examFinishDialogTitle, style: AppTextStyles.h3),
        content: Text(message, style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.examReviewQuestionsButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textInverse,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.examFinishAndSubmitButton),
          ),
        ],
      ),
    );

    if (shouldSubmit == true && context.mounted) {
      final attempt = await ref.read(examSessionProvider.notifier).submitExam();

      if (attempt == null && context.mounted) {
        final rawErr = ref.read(examSessionProvider).errorMessage;
        final err = (rawErr != null && rawErr.contains('signed in'))
            ? l10n.examAuthRequiredError
            : (rawErr ?? l10n.examSubmissionFailed);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: AppColors.logout,
            action: SnackBarAction(
              label: l10n.commonRetry,
              textColor: AppColors.textInverse,
              onPressed: () => _showFinishConfirmationDialog(
                context,
                ref.read(examSessionProvider),
              ),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(examSessionProvider);

    ref.listen<ExamSessionState>(examSessionProvider, (prev, next) {
      if (prev?.completedAttempt == null && next.completedAttempt != null) {
        _navigateToResults(next.completedAttempt!);
        return;
      }
      if (next.timedOut &&
          !next.isSubmitting &&
          next.completedAttempt == null &&
          next.errorMessage != null &&
          prev?.errorMessage != next.errorMessage &&
          mounted) {
        final rawErr = next.errorMessage!;
        final err = rawErr.contains('signed in')
            ? l10n.examAuthRequiredError
            : rawErr;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: AppColors.logout,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: l10n.commonRetry,
              textColor: AppColors.textInverse,
              onPressed: () => ref
                  .read(examSessionProvider.notifier)
                  .submitExam(autoSubmitted: true),
            ),
          ),
        );
      }
    });

    final timerColor = session.remainingSeconds <= 60
        ? AppColors.error
        : (session.remainingSeconds <= 300
              ? AppColors.warning
              : AppColors.primary);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _confirmExit(context);
        if (shouldExit && context.mounted) {
          ref.read(examSessionProvider.notifier).resetSession();
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/preliminary-check');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.exitExamTooltip,
            onPressed: () async {
              final shouldExit = await _confirmExit(context);
              if (shouldExit && context.mounted) {
                ref.read(examSessionProvider.notifier).resetSession();
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/preliminary-check');
                }
              }
            },
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.examSessionTitle,
              style: AppTextStyles.h3,
            ),
          ),
          actions: [
            if (!session.isLoading && session.questions.isNotEmpty) ...[
              Center(
                child: Container(
                  key: const ValueKey('exam_countdown_timer'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: timerColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    border: Border.all(
                      color: timerColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined, size: 14, color: timerColor),
                      const SizedBox(width: 4),
                      Text(
                        _formatCountdown(session.remainingSeconds),
                        style: AppTextStyles.caption.copyWith(
                          color: timerColor,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: session.isSubmitting
                    ? null
                    : () => _showFinishConfirmationDialog(context, session),
                child: Text(
                  l10n.commonFinish,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        body: SafeArea(child: _buildSessionBody(context, session)),
      ),
    );
  }

  Widget _buildSessionBody(BuildContext context, ExamSessionState session) {
    final l10n = context.l10n;
    if (session.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (session.isSubmitting && session.timedOut) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppConstants.spacingBase),
              Text(
                l10n.examTimeExpiredSubmitting,
                style: AppTextStyles.h3,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (session.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingBase),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppConstants.spacingBase),
              Text(session.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: AppConstants.spacingBase),
              AppButton(
                label: l10n.examGoBackButton,
                isFullWidth: false,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/preliminary-check');
                  }
                },
              ),
            ],
          ),
        ),
      );
    }

    if (session.questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingBase),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.quiz_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: AppConstants.spacingBase),
              Text(
                l10n.examNoQuestionsAvailable,
                style: AppTextStyles.h3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacingBase),
              AppButton(
                label: l10n.examReturnButton,
                isFullWidth: false,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/preliminary-check');
                  }
                },
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = session.currentQuestion;
    if (currentQuestion == null) {
      return const SizedBox.shrink();
    }

    final currentLanguage = ref.watch(languagePreferenceProvider);
    final forceOriginal = ref.watch(
      questionShowOriginalProvider(currentQuestion.id),
    );
    final hasOfficialEnglish =
        QuestionLocalizationResolver.hasGenuineEnglishTranslation(
          currentQuestion,
        );
    final translationAsync =
        (currentLanguage == AppLanguage.english && !hasOfficialEnglish)
            ? ref.watch(questionDynamicTranslationProvider(currentQuestion))
            : const AsyncValue<QuestionTranslationBundle?>.data(null);
    final translationBundle = translationAsync.asData?.value;

    final localizedQuestion = QuestionLocalizationResolver.resolveQuestion(
      question: currentQuestion,
      language: currentLanguage,
      dynamicTranslatedText: translationBundle?.questionText,
      forceOriginal: forceOriginal,
    );

    final progressRatio = (session.currentIndex + 1) / session.totalQuestions;

    return Column(
      children: [
        // Examination mode banner
        Container(
          width: double.infinity,
          color: AppColors.primarySubtle,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              const Icon(
                Icons.science_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.examDemoBanner,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Progress indicator
        LinearProgressIndicator(
          value: progressRatio,
          backgroundColor: AppColors.border,
          color: AppColors.primary,
          minHeight: 4,
        ),

        // Main question content (scrollable)
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question header: class & counter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSm,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            l10n.learningClassLabel(
                              currentQuestion.drivingClassId,
                            ),
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const LanguageSelectorPill(compact: true),
                      ],
                    ),
                    Text(
                      l10n.examCounter(
                        session.currentIndex + 1,
                        session.totalQuestions,
                      ),
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSm),

                // Question number badge & optional AI translation toggle
                Row(
                  children: [
                    Text(
                      '#${currentQuestion.questionNumber}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (translationBundle != null) ...[
                      if (localizedQuestion.isMachineTranslated) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 10,
                                color: Color(0xFFD97706),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                l10n.questionAiTranslationBadge,
                                style: AppTextStyles.caption.copyWith(
                                  color: const Color(0xFF92400E),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      InkWell(
                        onTap: () {
                          ref
                              .read(questionShowOriginalMapProvider.notifier)
                              .toggle(currentQuestion.id);
                        },
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            localizedQuestion.isOriginalForced
                                ? l10n.questionShowTranslationEn
                                : l10n.questionShowOriginalDe,
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXs),

                // Question text
                Text(
                  localizedQuestion.questionText,
                  style: AppTextStyles.h2.copyWith(fontSize: 18),
                ),
                if (localizedQuestion.secondaryText != null &&
                    localizedQuestion.secondaryText!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    localizedQuestion.secondaryText!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (localizedQuestion.showEnglishUnavailableWarning) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            localizedQuestion.warningMessage ??
                                QuestionLocalizationResolver.fallbackWarningMessage,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppConstants.spacingBase),

                // Optional illustration / diagram placeholder
                _buildQuestionDiagramPlaceholder(context, currentQuestion),

                const SizedBox(height: AppConstants.spacingBase),

                // Options list heading & selection mode hint
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppConstants.spacingSm,
                  runSpacing: 4,
                  children: [
                    Text(
                      currentQuestion.selectionMode ==
                              QuestionSelectionMode.multiple
                          ? l10n.examSelectAllCorrectAnswers
                          : l10n.examSelectSingleCorrectAnswer,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            currentQuestion.selectionMode ==
                                QuestionSelectionMode.multiple
                            ? AppColors.primarySubtle
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                      ),
                      child: Text(
                        currentQuestion.selectionMode ==
                                QuestionSelectionMode.multiple
                            ? l10n.questionMultipleChoice
                            : l10n.questionSingleChoice,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color:
                              currentQuestion.selectionMode ==
                                  QuestionSelectionMode.multiple
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSm),

                // Options
                ...currentQuestion.options.map((option) {
                  final isSelected = session.isOptionSelected(
                    currentQuestion.id,
                    option.id,
                  );
                  final isMultiple =
                      currentQuestion.selectionMode ==
                      QuestionSelectionMode.multiple;

                  return _buildAnswerOptionCard(
                    context: context,
                    option: option,
                    question: currentQuestion,
                    isSelected: isSelected,
                    isMultiple: isMultiple,
                    currentLanguage: currentLanguage,
                    dynamicTranslatedText:
                        translationBundle?.options[option.id],
                    forceOriginal: forceOriginal,
                    onTap: () {
                      ref
                          .read(examSessionProvider.notifier)
                          .toggleOption(
                            currentQuestion.id,
                            option.id,
                            currentQuestion.selectionMode,
                          );
                    },
                  );
                }),

                const SizedBox(height: AppConstants.spacingBase),
              ],
            ),
          ),
        ),

        // Bottom Controls: Previous / Next / Finish
        _buildBottomActionBar(context, session),
      ],
    );
  }

  Widget _buildQuestionDiagramPlaceholder(
    BuildContext context,
    Question question,
  ) {
    final l10n = context.l10n;
    if (question.mediaUrl != null && question.mediaUrl!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppConstants.spacingBase),
        child: QuestionMediaImage(
          mediaUrl: question.mediaUrl!,
          maxHeight: 200,
          showBorder: true,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.traffic_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppConstants.spacingBase),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.examDiagramTitle,
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.examDiagramSubtitle(question.drivingClassId),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptionCard({
    required BuildContext context,
    required QuestionAnswerOption option,
    required bool isSelected,
    bool isMultiple = false,
    required AppLanguage currentLanguage,
    Question? question,
    String? dynamicTranslatedText,
    bool forceOriginal = false,
    required VoidCallback onTap,
  }) {
    final localizedOption = QuestionLocalizationResolver.resolveOption(
      option: option,
      language: currentLanguage,
      question: question,
      dynamicTranslatedText: dynamicTranslatedText,
      forceOriginal: forceOriginal,
    );

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      onTap: onTap,
      borderColor: isSelected ? AppColors.primary : AppColors.border,
      backgroundColor: isSelected ? AppColors.primarySubtle : AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox or Radio indicator
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              shape: isMultiple ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: isMultiple ? BorderRadius.circular(4) : null,
              color: isSelected ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.textMuted,
                width: 2,
              ),
            ),
            child: isSelected
                ? Icon(
                    isMultiple ? Icons.check : Icons.circle,
                    size: isMultiple ? 14 : 10,
                    color: AppColors.textInverse,
                  )
                : null,
          ),
          const SizedBox(width: AppConstants.spacingBase),

          // Option text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedOption.text,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (localizedOption.secondaryText != null &&
                    localizedOption.secondaryText!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    localizedOption.secondaryText!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ExamSessionState session) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingBase,
        vertical: AppConstants.spacingSm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.05),
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Previous button
          Expanded(
            child: AppButton(
              label: context.l10n.commonPrevious,
              variant: AppButtonVariant.outline,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              onPressed: session.isFirstQuestion
                  ? null
                  : () {
                      ref.read(examSessionProvider.notifier).previousQuestion();
                    },
            ),
          ),
          const SizedBox(width: AppConstants.spacingBase),

          // Next / Finish button
          Expanded(
            child: session.isLastQuestion
                ? AppButton(
                    label: context.l10n.commonFinish,
                    variant: AppButtonVariant.primary,
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    isLoading: session.isSubmitting,
                    onPressed: session.isSubmitting
                        ? null
                        : () => _showFinishConfirmationDialog(context, session),
                  )
                : AppButton(
                    label: context.l10n.commonNext,
                    variant: AppButtonVariant.primary,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    onPressed: () {
                      ref.read(examSessionProvider.notifier).nextQuestion();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
