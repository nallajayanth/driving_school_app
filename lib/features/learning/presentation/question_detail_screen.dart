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
import '../domain/topic_localization_resolver.dart';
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
  final ScrollController _scrollController = ScrollController();
  Question? _activeQuestion;
  String? _lastRecordedQuestionId;
  bool _navigatingForward = true;

  @override
  void didUpdateWidget(covariant QuestionDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionNumber != widget.questionNumber ||
        oldWidget.questionId != widget.questionId ||
        oldWidget.initialQuestion?.id != widget.initialQuestion?.id) {
      _activeQuestion = null;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateToQuestion(Question target, {required bool forward}) {
    setState(() {
      _navigatingForward = forward;
      _activeQuestion = target;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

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
    final explicitQuestion = _activeQuestion ?? widget.initialQuestion;
    if (explicitQuestion != null) {
      _recordViewIfNeeded(explicitQuestion);
      return _buildScaffold(context, explicitQuestion);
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

    final classQuestions =
        ref.watch(classQuestionsProvider(question.drivingClassId)).asData?.value ??
        const <Question>[];
    final currentIndex = classQuestions.indexWhere(
      (q) => q.id == question.id || q.questionNumber == question.questionNumber,
    );
    final Question? previousQuestion =
        currentIndex > 0 ? classQuestions[currentIndex - 1] : null;
    final Question? nextQuestion =
        (currentIndex >= 0 && currentIndex < classQuestions.length - 1)
            ? classQuestions[currentIndex + 1]
            : null;
    final hasSideNav = previousQuestion != null || nextQuestion != null;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final sideGutter =
        hasSideNav ? (screenWidth < 360 ? 28.0 : 34.0) : AppConstants.spacingBase;

    final l10n = context.l10n;
    final localizedTopicName =
        (question.topic != null && question.topic!.trim().isNotEmpty)
        ? TopicLocalizationResolver.resolveCategory(
            question.topic,
            topicId: question.topicId,
            language: currentLanguage,
          )
        : null;
    final rawSubTopic = question.subTopic?.trim();
    final localizedSubTopic = (rawSubTopic != null && rawSubTopic.isNotEmpty)
        ? TopicLocalizationResolver.resolveSubTopic(
            rawSubTopic,
            topicId: question.topicId,
            fallbackTopic: question.topic,
            language: currentLanguage,
          )
        : null;
    final showDistinctSubTopic =
        localizedSubTopic != null &&
        localizedSubTopic.isNotEmpty &&
        localizedSubTopic.toLowerCase() !=
            (localizedTopicName ?? '').trim().toLowerCase();
    final localizedClassification =
        (question.classification != null &&
            question.classification!.trim().isNotEmpty)
        ? TopicLocalizationResolver.resolveClassification(
            question.classification,
            language: currentLanguage,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.questionTitle(question.questionNumber),
              style: AppTextStyles.h3.copyWith(fontSize: 17),
            ),
            if (currentIndex >= 0 && classQuestions.isNotEmpty)
              Text(
                '${currentIndex + 1} / ${classQuestions.length}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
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
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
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
      body: GestureDetector(
        onHorizontalDragEnd: hasSideNav
            ? (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -350 && nextQuestion != null) {
                  _navigateToQuestion(nextQuestion, forward: true);
                } else if (velocity > 350 && previousQuestion != null) {
                  _navigateToQuestion(previousQuestion, forward: false);
                }
              }
            : null,
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final offsetBegin = Offset(_navigatingForward ? 0.06 : -0.06, 0);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: offsetBegin,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: SingleChildScrollView(
                key: ValueKey(question.id),
                controller: _scrollController,
                padding: EdgeInsets.fromLTRB(
                  sideGutter,
                  10,
                  sideGutter,
                  AppConstants.spacingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Clean Top Status Row: Essential Pills + Reviewed Toggle
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MetaPill(
                          label: l10n.learningClassLabel(
                            question.drivingClassId,
                          ),
                          backgroundColor: AppColors.primarySubtle,
                          foregroundColor: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                        _MetaPill(
                          label: isMultiple
                              ? l10n.questionMultipleChoice
                              : l10n.questionSingleChoice,
                          icon: isMultiple
                              ? Icons.check_box_outlined
                              : (isUnknown
                                    ? Icons.help_outline
                                    : Icons.radio_button_checked),
                          backgroundColor: isMultiple
                              ? AppColors.surface
                              : (isUnknown
                                    ? AppColors.surfaceVariant
                                    : AppColors.box3Background),
                          foregroundColor: isMultiple
                              ? AppColors.textSecondary
                              : (isUnknown
                                    ? AppColors.textSecondary
                                    : AppColors.success),
                          borderColor: AppColors.border,
                        ),
                        if (question.points != null && question.points! > 0)
                          _MetaPill(
                            label: l10n.commonPointsCount(question.points!),
                            backgroundColor: AppColors.primarySubtle,
                            foregroundColor: AppColors.primary,
                            fontWeight: FontWeight.w700,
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
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusPill,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: isReviewed
                                  ? AppColors.box3Background
                                  : AppColors.surface,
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
                                  size: 13,
                                  color: isReviewed
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isReviewed
                                      ? l10n.questionReviewedBadge
                                      : l10n.questionMarkAsReviewed,
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 11,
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

                    // Subtle Topic Breadcrumb Line (deduplicated & localized)
                    if ((localizedTopicName != null &&
                            localizedTopicName.isNotEmpty) ||
                        showDistinctSubTopic ||
                        (localizedClassification != null &&
                            localizedClassification.isNotEmpty)) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (localizedTopicName != null &&
                              localizedTopicName.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.folder_outlined,
                                  size: 13,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  question.topicId != null
                                      ? l10n.questionTopicLabel(
                                          question.topicId!,
                                          localizedTopicName,
                                        )
                                      : localizedTopicName,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          if (showDistinctSubTopic)
                            _MetaPill(
                              label: localizedSubTopic,
                              backgroundColor: AppColors.surfaceVariant,
                              foregroundColor: AppColors.textSecondary,
                            ),
                          if (localizedClassification != null &&
                              localizedClassification.isNotEmpty)
                            _MetaPill(
                              label: localizedClassification,
                              backgroundColor: AppColors.surfaceVariant,
                              foregroundColor: AppColors.textSecondary,
                            ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 10),

                    // Elevated Question Statement Card
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      elevation: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (translationAsync.isLoading) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: Icon(
                                      Icons.sync_rounded,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      l10n.questionTranslatingOnDevice,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primary,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (translationBundle != null) ...[
                            Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: TextButton.icon(
                                  key: const Key('toggle_translation_button'),
                                  onPressed: () {
                                    ref
                                        .read(
                                          questionShowOriginalMapProvider
                                              .notifier,
                                        )
                                        .toggle(question.id);
                                  },
                                  icon: Icon(
                                    localizedQuestion.isOriginalForced
                                        ? Icons.translate_rounded
                                        : Icons.description_outlined,
                                    size: 13,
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
                                    minimumSize: Size.zero,
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: AppColors.primarySubtle,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusPill,
                                      ),
                                      side: const BorderSide(
                                        color: AppColors.primary,
                                        width: 0.9,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          Text(
                            localizedQuestion.questionText,
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                              height: 1.38,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          if (localizedQuestion.secondaryText != null &&
                              localizedQuestion.secondaryText!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: AppColors.border,
                                    width: 2.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 1),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySubtle,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      localizedQuestion.isOriginalForced
                                          ? 'EN'
                                          : 'DE',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      localizedQuestion.secondaryText!,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 12.5,
                                        height: 1.35,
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
                                color: AppColors.surfaceVariant.withValues(
                                  alpha: 0.7,
                                ),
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
                                          QuestionLocalizationResolver
                                              .fallbackWarningMessage,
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
                            const SizedBox(height: 10),
                            QuestionMediaImage(
                              mediaUrl: question.mediaUrl!,
                              maxHeight: 195,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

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
    ),
            if (previousQuestion != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: _SideNavArrowButton(
                    key: const ValueKey('question_prev_button'),
                    icon: Icons.chevron_left_rounded,
                    tooltip: l10n.commonPrevious,
                    onTap: () => _navigateToQuestion(
                      previousQuestion,
                      forward: false,
                    ),
                  ),
                ),
              ),
            if (nextQuestion != null)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: _SideNavArrowButton(
                    key: const ValueKey('question_next_button'),
                    icon: Icons.chevron_right_rounded,
                    tooltip: l10n.commonNext,
                    onTap: () => _navigateToQuestion(
                      nextQuestion,
                      forward: true,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.borderColor,
    this.fontWeight = FontWeight.w600,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final Color? borderColor;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: foregroundColor,
                fontWeight: fontWeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNavArrowButton extends StatelessWidget {
  const _SideNavArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.22),
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 23, 42, 0.10),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 28,
              height: 58,
              child: Center(
                child: Icon(
                  icon,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
