import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/language_selector_pill.dart';
import '../../../l10n/l10n_extension.dart';
import '../../localization/data/on_device_translation_service.dart';
import '../../localization/domain/app_language.dart';
import '../../localization/presentation/language_providers.dart';
import '../../localization/presentation/translation_providers.dart';
import '../../progress/domain/student_question_progress.dart';
import '../../progress/presentation/progress_providers.dart';
import '../domain/question.dart';
import '../domain/question_localization_resolver.dart';
import 'learning_providers.dart';
import 'widgets/question_media_image.dart';

/// Question detail / preview screen reached when a user selects or searches a question.
///
/// Features (Phase 12):
/// - Automatically records question view in Cloud Firestore (`users/{uid}/question_progress/{questionId}`).
/// - Updates active resume learning checkpoint (`users/{uid}/learning_state/current`).
/// - Interactive single and multiple option selection with real-time persistence.
/// - Bookmark / Unbookmark action with immediate visual feedback.
/// - Manual "Mark as Reviewed" action chip.
/// - Option selection reset action.
/// - Preserves selections per-question across screen navigation.
/// - Shows clear indicators for multiple-choice vs single-choice questions.
/// - Enforces Phase 12 security: direct client Firestore ops, zero grading, answer keys denied.
class QuestionDetailScreen extends ConsumerStatefulWidget {
  const QuestionDetailScreen({
    super.key,
    required this.questionNumber,
    this.questionId,
    this.initialQuestion,
  });

  final int questionNumber;
  final String? questionId;
  final Question? initialQuestion;

  @override
  ConsumerState<QuestionDetailScreen> createState() =>
      _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends ConsumerState<QuestionDetailScreen> {
  String? _lastRecordedQuestionId;

  void _recordViewIfNeeded(Question question) {
    if (_lastRecordedQuestionId == question.id) return;
    _lastRecordedQuestionId = question.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(learningProgressRepositoryProvider)
          .recordQuestionViewed(
            questionId: question.id,
            moduleCode: question.drivingClassId,
            topic: question.topic,
            questionNumber: question.questionNumber,
          );
      ref
          .read(learningProgressRepositoryProvider)
          .updateResumeLearningState(
            moduleCode: question.drivingClassId,
            questionId: question.id,
            questionNumber: question.questionNumber,
            questionText: question.text,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialQuestion != null) {
      _recordViewIfNeeded(widget.initialQuestion!);
      return _buildScaffold(context, widget.initialQuestion!);
    }

    final questionAsync =
        (widget.questionId != null && widget.questionId!.trim().isNotEmpty)
        ? ref.watch(questionByIdProvider(widget.questionId!.trim()))
        : ref.watch(questionLookupProvider(widget.questionNumber));

    return questionAsync.when(
      data: (question) {
        if (question == null) {
          final l10n = context.l10n;
          return Scaffold(
            appBar: AppBar(
              title: Text(
                l10n.questionTitle(widget.questionNumber),
                style: AppTextStyles.h3,
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.backTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      size: 56,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: AppConstants.spacingBase),
                    Text(
                      l10n.questionNotFoundTitle(widget.questionNumber),
                      style: AppTextStyles.h2,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      l10n.questionNotFoundSubtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        _recordViewIfNeeded(question);
        return _buildScaffold(context, question);
      },
      loading: () => Scaffold(
        appBar: AppBar(
          title: Text(
            context.l10n.questionTitle(widget.questionNumber),
            style: AppTextStyles.h3,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: context.l10n.backTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(
          title: Text(
            context.l10n.questionTitle(widget.questionNumber),
            style: AppTextStyles.h3,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: context.l10n.backTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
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
                Text(context.l10n.questionErrorLoading, style: AppTextStyles.h3),
                const SizedBox(height: AppConstants.spacingSm),
                Text(err.toString(), textAlign: TextAlign.center),
                const SizedBox(height: AppConstants.spacingBase),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(
                    questionLookupProvider(widget.questionNumber),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context, Question question) {
    final selectedOptions = ref.watch(
      questionSelectedOptionsProvider(question.id),
    );
    final isBookmarked = ref.watch(isQuestionBookmarkedProvider(question.id));
    final progress = ref.watch(singleQuestionProgressProvider(question.id));
    final isReviewed = progress?.studyStatus == StudyStatus.reviewed;
    final isMultiple = question.selectionMode == QuestionSelectionMode.multiple;
    final isUnknown = question.selectionMode == QuestionSelectionMode.unknown;

    // Check Answer state
    final checkAsync = ref.watch(questionCheckProvider(question.id));
    final checkResult = checkAsync.asData?.value;
    final isChecked = checkResult != null;
    final isExamCorrect = checkResult?.isCorrect == true;
    final correctOptionIds = checkResult?.correctOptionIds ?? const <String>[];
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final forceOriginal = ref.watch(questionShowOriginalProvider(question.id));
    final hasOfficialEnglish =
        QuestionLocalizationResolver.hasGenuineEnglishTranslation(question);
    final translationAsync =
        (currentLanguage == AppLanguage.english && !hasOfficialEnglish)
            ? ref.watch(questionDynamicTranslationProvider(question))
            : const AsyncValue<QuestionTranslationBundle?>.data(null);
    final translationBundle = translationAsync.asData?.value;

    final localizedQuestion = QuestionLocalizationResolver.resolveQuestion(
      question: question,
      language: currentLanguage,
      dynamicTranslatedText: translationBundle?.questionText,
      forceOriginal: forceOriginal,
    );

    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.questionTitle(question.questionNumber),
          style: AppTextStyles.h3,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          // Interactive Language Selector Pill
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: LanguageSelectorPill(),
            ),
          ),

          // Bookmark Action
          IconButton(
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? const Color(0xFFF59E0B) : null,
            ),
            tooltip: isBookmarked
                ? l10n.removeBookmarkTooltip
                : l10n.bookmarkQuestionTooltip,
            onPressed: () {
              ref
                  .read(learningProgressRepositoryProvider)
                  .toggleBookmark(
                    questionId: question.id,
                    moduleCode: question.drivingClassId,
                    topic: question.topic,
                    questionNumber: question.questionNumber,
                    questionText: question.text,
                  );
            },
          ),

          // Reset selection button
          if (selectedOptions.isNotEmpty)
            TextButton(
              onPressed: () {
                ref
                    .read(questionCheckResultsProvider.notifier)
                    .reset(question.id);
                ref
                    .read(questionStudySelectionProvider.notifier)
                    .clearQuestion(
                      question.id,
                      moduleCode: question.drivingClassId,
                      topic: question.topic,
                      questionNumber: question.questionNumber,
                    );
              },
              child: Text(
                l10n.commonReset,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Metadata chips row
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Class chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Text(
                    l10n.learningClassLabel(question.drivingClassId),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                // Question canonical ID badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    question.id,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Selection Mode Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isMultiple
                        ? AppColors.primarySubtle
                        : (isUnknown
                              ? AppColors.surfaceVariant
                              : AppColors.box3Background),
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    border: Border.all(
                      color: isMultiple
                          ? AppColors.primary
                          : (isUnknown ? AppColors.border : AppColors.success),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isMultiple
                            ? Icons.check_box_outlined
                            : (isUnknown
                                  ? Icons.help_outline
                                  : Icons.radio_button_checked),
                        size: 13,
                        color: isMultiple
                            ? AppColors.primaryDark
                            : (isUnknown
                                  ? AppColors.textSecondary
                                  : AppColors.success),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isMultiple
                            ? l10n.questionMultipleChoice
                            : l10n.questionSingleChoice,
                        style: AppTextStyles.label.copyWith(
                          color: isMultiple
                              ? AppColors.primaryDark
                              : (isUnknown
                                    ? AppColors.textSecondary
                                    : AppColors.success),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Mark as Reviewed Interactive Chip
                InkWell(
                  onTap: () {
                    ref
                        .read(learningProgressRepositoryProvider)
                        .markQuestionReviewed(
                          questionId: question.id,
                          moduleCode: question.drivingClassId,
                          reviewed: !isReviewed,
                          topic: question.topic,
                          questionNumber: question.questionNumber,
                        );
                  },
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isReviewed
                          ? AppColors.box3Background
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                      border: Border.all(
                        color: isReviewed
                            ? AppColors.success
                            : AppColors.border,
                        width: isReviewed ? 1.2 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isReviewed
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 14,
                          color: isReviewed
                              ? AppColors.success
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isReviewed
                              ? l10n.questionReviewedBadge
                              : l10n.questionMarkAsReviewed,
                          style: AppTextStyles.label.copyWith(
                            color: isReviewed
                                ? AppColors.success
                                : AppColors.textSecondary,
                            fontWeight: isReviewed
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Topic and metadata row
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (question.topic != null && question.topic!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_open_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          question.topicId != null
                              ? l10n.questionTopicLabel(
                                  question.topicId!,
                                  question.topic!,
                                )
                              : _formatTopicTitle(question.topic!),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (question.subTopic != null && question.subTopic!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Text(
                      question.subTopic!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (question.classification != null &&
                    question.classification!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Text(
                      question.classification!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (question.points != null && question.points! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Text(
                      l10n.commonPointsCount(question.points!),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: AppConstants.spacingMd),

            // Question Statement Card (Bilingual Support)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // On-Device Translation Status / Toggle Bar
                  if (translationAsync.isLoading) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: Icon(
                              Icons.sync_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.questionTranslatingOnDevice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (translationBundle != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (localizedQuestion.isMachineTranslated)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFF59E0B)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 11,
                                    color: Color(0xFFD97706),
                                  ),
                                  const SizedBox(width: 4),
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
                          TextButton.icon(
                            key: const Key('toggle_translation_button'),
                            onPressed: () {
                              ref
                                  .read(
                                    questionShowOriginalMapProvider.notifier,
                                  )
                                  .toggle(question.id);
                            },
                            icon: Icon(
                              localizedQuestion.isOriginalForced
                                  ? Icons.translate_rounded
                                  : Icons.description_outlined,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              localizedQuestion.isOriginalForced
                                  ? l10n.questionShowTranslationEn
                                  : l10n.questionShowOriginalDe,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              visualDensity: VisualDensity.compact,
                              backgroundColor: AppColors.primarySubtle,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    localizedQuestion.questionText,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      height: 1.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (localizedQuestion.secondaryText != null &&
                      localizedQuestion.secondaryText!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            margin: const EdgeInsets.only(right: 6, top: 1),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'DE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              localizedQuestion.secondaryText!,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (localizedQuestion.showEnglishUnavailableWarning) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              localizedQuestion.warningMessage ??
                                  QuestionLocalizationResolver.fallbackWarningMessage,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Display media illustration from HTTPS storage
                  if (question.mediaUrl != null &&
                      question.mediaUrl!.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spacingBase),
                    QuestionMediaImage(mediaUrl: question.mediaUrl!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingBase),

            // Options Header & Instructions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isMultiple
                        ? l10n.questionSelectAllCorrect
                        : l10n.questionSelectSingleCorrect,
                    style: AppTextStyles.h3.copyWith(fontSize: 15),
                  ),
                ),
                if (selectedOptions.isNotEmpty)
                  Text(
                    l10n.questionSelectedCount(selectedOptions.length),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),

            // Unknown Mode Warning Banner
            if (isUnknown)
              Container(
                margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.questionUnknownModeNotice,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Interactive Answer Options
            ...question.options.map((option) {
              final isSelected = selectedOptions.contains(option.id);
              final isCorrectOption =
                  isChecked && correctOptionIds.contains(option.id);
              final isIncorrectSelection =
                  isChecked && isSelected && !isCorrectOption;

              final localizedOption =
                  QuestionLocalizationResolver.resolveOption(
                option: option,
                language: currentLanguage,
                question: question,
                dynamicTranslatedText: translationBundle?.options[option.id],
                forceOriginal: forceOriginal,
              );

              // Color determination
              Color borderColor = isSelected ? AppColors.primary : AppColors.border;
              Color backgroundColor = isSelected
                  ? AppColors.primarySubtle
                  : AppColors.surface;

              if (isChecked) {
                if (isCorrectOption) {
                  borderColor = AppColors.success;
                  backgroundColor = AppColors.box3Background;
                } else if (isIncorrectSelection) {
                  borderColor = AppColors.error;
                  backgroundColor = AppColors.logoutBackground;
                } else {
                  borderColor = AppColors.border.withValues(alpha: 0.6);
                  backgroundColor = AppColors.surface;
                }
              }

              return AppCard(
                margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
                onTap: isUnknown
                    ? null
                    : () {
                        // Reset verification if user changes selection
                        if (isChecked) {
                          ref
                              .read(questionCheckResultsProvider.notifier)
                              .reset(question.id);
                        }
                        ref
                            .read(questionStudySelectionProvider.notifier)
                            .toggleOption(
                              question.id,
                              option.id,
                              question.selectionMode,
                              moduleCode: question.drivingClassId,
                              topic: question.topic,
                              questionNumber: question.questionNumber,
                            );
                      },
                borderColor: borderColor,
                backgroundColor: backgroundColor,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Checkbox or Radio Icon
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        shape: isMultiple
                            ? BoxShape.rectangle
                            : BoxShape.circle,
                        borderRadius: isMultiple
                            ? BorderRadius.circular(4)
                            : null,
                        color: isChecked
                            ? (isCorrectOption
                                  ? AppColors.success
                                  : (isIncorrectSelection
                                        ? AppColors.error
                                        : Colors.transparent))
                            : (isSelected
                                  ? AppColors.primary
                                  : Colors.transparent),
                        border: Border.all(
                          color: isChecked
                              ? (isCorrectOption
                                    ? AppColors.success
                                    : (isIncorrectSelection
                                          ? AppColors.error
                                          : AppColors.textMuted))
                              : (isSelected
                                    ? AppColors.primary
                                    : AppColors.textMuted),
                          width: 2,
                        ),
                      ),
                      child: isChecked
                          ? (isCorrectOption
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : (isIncorrectSelection
                                      ? const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null))
                          : (isSelected
                                ? Icon(
                                    isMultiple ? Icons.check : Icons.circle,
                                    size: isMultiple ? 14 : 10,
                                    color: AppColors.textInverse,
                                  )
                                : null),
                    ),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedOption.text,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isChecked
                                  ? (isCorrectOption
                                        ? AppColors.textPrimary
                                        : (isIncorrectSelection
                                              ? AppColors.error
                                              : AppColors.textSecondary))
                                  : (isSelected
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary),
                              fontWeight: isSelected || isCorrectOption
                                  ? FontWeight.w600
                                  : FontWeight.w400,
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
                                fontSize: 13,
                              ),
                            ),
                          ],
                          if (isCorrectOption) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 13,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.questionCorrectAnswerLabel,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ] else if (isIncorrectSelection) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cancel_rounded,
                                  size: 13,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.questionIncorrectSelectionLabel,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Error display if validation failed
            if (checkAsync.hasError) ...[
              const SizedBox(height: AppConstants.spacingSm),
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                decoration: BoxDecoration(
                  color: AppColors.logoutBackground,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formatVerificationError(l10n, checkAsync.error),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(questionCheckResultsProvider.notifier)
                            .checkAnswer(
                              questionId: question.id,
                              selectedOptionIds: selectedOptions.toList(),
                              moduleCode: question.drivingClassId,
                              topic: question.topic,
                              questionNumber: question.questionNumber,
                            );
                      },
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
            ],

            // Verification Result Feedback Banner
            if (isChecked) ...[
              const SizedBox(height: AppConstants.spacingBase),
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                decoration: BoxDecoration(
                  color: isExamCorrect
                      ? AppColors.box3Background
                      : AppColors.logoutBackground,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(
                    color: isExamCorrect ? AppColors.success : AppColors.error,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isExamCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: isExamCorrect
                              ? AppColors.success
                              : AppColors.error,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isExamCorrect
                                ? l10n.questionResultCorrectTitle
                                : l10n.questionResultIncorrectTitle,
                            style: AppTextStyles.h3.copyWith(
                              color: isExamCorrect
                                  ? AppColors.success
                                  : AppColors.error,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (checkResult.explanation != null &&
                        checkResult.explanation!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        checkResult.explanation!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ] else if (!isExamCorrect) ...[
                      const SizedBox(height: 6),
                      Text(
                        isMultiple
                            ? l10n.questionMultipleHint
                            : l10n.questionSingleHint,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingBase),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(questionCheckResultsProvider.notifier)
                            .reset(question.id);
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.questionTryAgain),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Check Answer Action Controls
              const SizedBox(height: AppConstants.spacingBase),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: selectedOptions.isEmpty ||
                              checkAsync.isLoading ||
                              isUnknown
                          ? null
                          : () {
                              ref
                                  .read(
                                    questionCheckResultsProvider.notifier,
                                  )
                                  .checkAnswer(
                                    questionId: question.id,
                                    selectedOptionIds: selectedOptions.toList(),
                                    moduleCode: question.drivingClassId,
                                    topic: question.topic,
                                    questionNumber: question.questionNumber,
                                  );
                            },
                      icon: checkAsync.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.fact_check_outlined, size: 20),
                      label: Text(
                        checkAsync.isLoading
                            ? l10n.questionChecking
                            : l10n.questionCheckAnswer,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMd,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (selectedOptions.isNotEmpty && !checkAsync.isLoading) ...[
                    const SizedBox(width: AppConstants.spacingSm),
                    OutlinedButton(
                      onPressed: () {
                        ref
                            .read(questionCheckResultsProvider.notifier)
                            .reset(question.id);
                        ref
                            .read(questionStudySelectionProvider.notifier)
                            .clearQuestion(
                              question.id,
                              moduleCode: question.drivingClassId,
                              topic: question.topic,
                              questionNumber: question.questionNumber,
                            );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMd,
                          ),
                        ),
                      ),
                      child: Text(l10n.questionResetSelections),
                    ),
                  ],
                ],
              ),
            ],

            const SizedBox(height: AppConstants.spacingBase),

            // Study Information Notice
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
                    Icons.security_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.questionPracticeNotice,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTopicTitle(String rawTopic) {
    return rawTopic
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
  }

  String _formatVerificationError(AppLocalizations l10n, Object? error) {
    if (error is ApiException) {
      if (error.isUnauthorized) {
        return l10n.questionErrUnauthorized;
      }
      if (error.isNotFound) {
        return l10n.questionErrKeyNotFound;
      }
      if (error.isNetworkError) {
        return l10n.questionErrNetwork;
      }
      return error.message;
    }
    return l10n.questionErrVerification;
  }
}
