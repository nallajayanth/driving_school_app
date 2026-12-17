import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ads/ads_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/language_selector_pill.dart';
import '../../../core/widgets/motion_widgets.dart';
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

/// Question detail / study studio screen reached when a user selects or searches a question.
///
/// Features:
/// - Automatically records question view in Cloud Firestore (`users/{uid}/question_progress/{questionId}`).
/// - Updates active resume learning checkpoint (`users/{uid}/learning_state/current`).
/// - Interactive single and multiple option selection with real-time persistence.
/// - Bookmark / Unbookmark action with immediate visual feedback.
/// - Manual "Mark as Reviewed" action chip.
/// - Option selection reset action & immediate server-verified answer checking.
/// - Tap-to-zoom traffic photo viewer, bilingual DE/EN study toggle, and edge navigation.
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
    ref.read(adServiceProvider).onQuestionStepNavigated(
      adsEnabled: ref.read(adsEnabledProvider),
      onComplete: () {
        if (!mounted) return;
        setState(() {
          _navigatingForward = forward;
          _activeQuestion = target;
        });
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      },
    );
  }

  void _resetQuestionSelections(Question question) {
    ref.read(questionCheckResultsProvider.notifier).reset(question.id);
    ref
        .read(questionStudySelectionProvider.notifier)
        .clearQuestion(
          question.id,
          moduleCode: question.drivingClassId,
          topic: question.topic,
          questionNumber: question.questionNumber,
        );
  }

  void _verifyQuestionAnswer(Question question, Set<String> selectedOptions) {
    ref
        .read(questionCheckResultsProvider.notifier)
        .checkAnswer(
          questionId: question.id,
          selectedOptionIds: selectedOptions.toList(),
          moduleCode: question.drivingClassId,
          topic: question.topic,
          questionNumber: question.questionNumber,
        );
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
            backgroundColor: AppColors.background,
            appBar: _buildFallbackAppBar(context),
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
        backgroundColor: AppColors.background,
        appBar: _buildFallbackAppBar(context),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildFallbackAppBar(context),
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

  PreferredSizeWidget _buildFallbackAppBar(BuildContext context) {
    final l10n = context.l10n;
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      title: Text(l10n.questionTitle(widget.questionNumber), style: AppTextStyles.h3),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: l10n.backTooltip,
        onPressed: () => Navigator.of(context).pop(),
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
        hasSideNav ? (screenWidth < 360 ? 24.0 : 28.0) : AppConstants.spacingBase;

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
      backgroundColor: AppColors.background,
      appBar: _buildStudioAppBar(
        context,
        question: question,
        currentIndex: currentIndex,
        totalQuestions: classQuestions.length,
        isBookmarked: isBookmarked,
        hasSelections: selectedOptions.isNotEmpty,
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
                  14,
                  sideGutter,
                  AppConstants.spacing2xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Streamlined Metadata & Review Strip
                    _buildMetadataCockpit(
                      context,
                      question: question,
                      isMultiple: isMultiple,
                      isUnknown: isUnknown,
                      isReviewed: isReviewed,
                      localizedTopicName: localizedTopicName,
                      localizedSubTopic:
                          showDistinctSubTopic ? localizedSubTopic : null,
                      localizedClassification: localizedClassification,
                    ),
                    const SizedBox(height: 12),

                    // 2. Hero Studio Question Card
                    _buildQuestionStatementCard(
                      context,
                      question: question,
                      localizedQuestion: localizedQuestion,
                      translationAsync: translationAsync,
                      translationBundle: translationBundle,
                    ),
                    const SizedBox(height: 16),

                    // 3. Answer Options Section Header
                    _buildOptionsHeader(
                      context,
                      isMultiple: isMultiple,
                      selectedCount: selectedOptions.length,
                    ),
                    const SizedBox(height: 10),

                    if (isUnknown) _buildUnknownModeNotice(context),

                    // 4. Interactive Answer Choice Cards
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
                            dynamicTranslatedText:
                                translationBundle?.options[option.id],
                            forceOriginal: forceOriginal,
                          );

                      return _OptionChoiceCard(
                        text: localizedOption.text,
                        secondaryText: localizedOption.secondaryText,
                        isMultiple: isMultiple,
                        isSelected: isSelected,
                        isChecked: isChecked,
                        isCorrectOption: isCorrectOption,
                        isIncorrectSelection: isIncorrectSelection,
                        disabled: isUnknown,
                        correctLabel: l10n.questionCorrectAnswerLabel,
                        incorrectLabel: l10n.questionIncorrectSelectionLabel,
                        onTap: () {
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
                      );
                    }),

                    // 5. Verification Error Banner
                    if (checkAsync.hasError) ...[
                      const SizedBox(height: 6),
                      _buildVerificationErrorBanner(
                        context,
                        error: checkAsync.error,
                        onRetry: () =>
                            _verifyQuestionAnswer(question, selectedOptions),
                      ),
                    ],

                    // 6. Action Bar or Verified Result Banner
                    const SizedBox(height: 8),
                    if (isChecked)
                      _buildVerifiedFeedbackSection(
                        context,
                        question: question,
                        isExamCorrect: isExamCorrect,
                        isMultiple: isMultiple,
                        explanation: checkResult.explanation,
                        nextQuestion: nextQuestion,
                      )
                    else
                      _buildActionControlsRow(
                        context,
                        question: question,
                        selectedOptions: selectedOptions,
                        isChecking: checkAsync.isLoading,
                        isUnknown: isUnknown,
                      ),

                    const SizedBox(height: 16),

                    // 7. Compact Practice Notice Footer
                    _buildPracticeNotice(context),
                  ],
                ),
              ),
            ),
            if (previousQuestion != null)
              Align(
                alignment: Alignment.centerLeft,
                child: _SideNavArrowButton(
                  key: const ValueKey('question_prev_button'),
                  icon: Icons.chevron_left_rounded,
                  tooltip: l10n.commonPrevious,
                  isLeftEdge: true,
                  onTap: () => _navigateToQuestion(
                    previousQuestion,
                    forward: false,
                  ),
                ),
              ),
            if (nextQuestion != null)
              Align(
                alignment: Alignment.centerRight,
                child: _SideNavArrowButton(
                  key: const ValueKey('question_next_button'),
                  icon: Icons.chevron_right_rounded,
                  tooltip: l10n.commonNext,
                  isLeftEdge: false,
                  onTap: () => _navigateToQuestion(
                    nextQuestion,
                    forward: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildStudioAppBar(
    BuildContext context, {
    required Question question,
    required int currentIndex,
    required int totalQuestions,
    required bool isBookmarked,
    required bool hasSelections,
  }) {
    final l10n = context.l10n;
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 0,
      leadingWidth: 54,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: _HeaderIconSurface(
            tooltip: l10n.backTooltip,
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(
              Icons.arrow_back,
              size: 20,
              color: AppColors.primaryNavy,
            ),
          ),
        ),
      ),
      title: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.questionTitle(question.questionNumber),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h3.copyWith(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryNavy,
              ),
            ),
            if (currentIndex >= 0 && totalQuestions > 0)
              Text(
                '${currentIndex + 1} / $totalQuestions',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
      actions: [
        const Center(
          child: Padding(
            padding: EdgeInsets.only(right: 6),
            child: LanguageSelectorPill(),
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.only(right: hasSelections ? 6 : 12),
            child: _HeaderIconSurface(
              tooltip: isBookmarked
                  ? l10n.removeBookmarkTooltip
                  : l10n.bookmarkQuestionTooltip,
              backgroundColor: isBookmarked
                  ? AppColors.warningSubtle
                  : AppColors.surfaceVariant,
              borderColor: isBookmarked
                  ? AppColors.warningBorder
                  : AppColors.border,
              onTap: () {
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
              child: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 20,
                color: isBookmarked
                    ? const Color(0xFFD97706)
                    : AppColors.primaryNavy,
              ),
            ),
          ),
        ),
        if (hasSelections)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Material(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: InkWell(
                  onTap: () => _resetQuestionSelections(question),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      l10n.commonReset,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          width: double.infinity,
          color: AppColors.border,
        ),
      ),
    );
  }

  Widget _buildMetadataCockpit(
    BuildContext context, {
    required Question question,
    required bool isMultiple,
    required bool isUnknown,
    required bool isReviewed,
    required String? localizedTopicName,
    required String? localizedSubTopic,
    required String? localizedClassification,
  }) {
    final l10n = context.l10n;
    final hasTopicRow =
        (localizedTopicName != null && localizedTopicName.isNotEmpty) ||
        (localizedSubTopic != null && localizedSubTopic.isNotEmpty) ||
        (localizedClassification != null && localizedClassification.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MetaPill(
              label: l10n.learningClassLabel(question.drivingClassId),
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: Colors.white,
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
              backgroundColor: AppColors.surface,
              foregroundColor:
                  isUnknown ? AppColors.textSecondary : AppColors.primaryDark,
              borderColor: AppColors.border,
            ),
            if (question.points != null && question.points! > 0)
              _MetaPill(
                label: l10n.commonPointsCount(question.points!),
                icon: Icons.bolt_rounded,
                backgroundColor: AppColors.box1Background,
                foregroundColor: const Color(0xFFB45309),
                borderColor: AppColors.box1Border,
                fontWeight: FontWeight.w700,
              ),
            _ReviewedTogglePill(
              isReviewed: isReviewed,
              label: isReviewed
                  ? l10n.questionReviewedBadge
                  : l10n.questionMarkAsReviewed,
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
            ),
          ],
        ),
        if (hasTopicRow) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (localizedTopicName != null && localizedTopicName.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.folder_outlined,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          question.topicId != null
                              ? l10n.questionTopicLabel(
                                  question.topicId!,
                                  localizedTopicName,
                                )
                              : localizedTopicName,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryNavy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (localizedSubTopic != null && localizedSubTopic.isNotEmpty)
                  _MetaPill(
                    label: localizedSubTopic,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textSecondary,
                    borderColor: AppColors.border,
                  ),
                if (localizedClassification != null &&
                    localizedClassification.isNotEmpty)
                  _MetaPill(
                    label: localizedClassification,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textSecondary,
                    borderColor: AppColors.border,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuestionStatementCard(
    BuildContext context, {
    required Question question,
    required LocalizedQuestionText localizedQuestion,
    required AsyncValue<QuestionTranslationBundle?> translationAsync,
    required QuestionTranslationBundle? translationBundle,
  }) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.06),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Studio Accent Strip
          Container(
            height: 3.5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.accentIndigo,
                  AppColors.accentTeal,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (translationAsync.isLoading)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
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
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              l10n.questionTranslatingOnDevice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (translationBundle != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TranslationTogglePill(
                        isOriginalForced: localizedQuestion.isOriginalForced,
                        label: localizedQuestion.isOriginalForced
                            ? l10n.questionShowTranslationEn
                            : l10n.questionShowOriginalDe,
                        onTap: () {
                          ref
                              .read(questionShowOriginalMapProvider.notifier)
                              .toggle(question.id);
                        },
                      ),
                    ),
                  ),

                // Primary Question Statement
                Text(
                  localizedQuestion.questionText,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                    height: 1.42,
                    letterSpacing: -0.15,
                    color: AppColors.primaryNavy,
                  ),
                ),

                // Original Bilingual Reference Block
                if (localizedQuestion.secondaryText != null &&
                    localizedQuestion.secondaryText!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            localizedQuestion.isOriginalForced ? 'EN' : 'DE',
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            localizedQuestion.secondaryText!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Missing English Translation Notice
                if (localizedQuestion.showEnglishUnavailableWarning) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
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

                // Traffic Scene / Sign Illustration with Zoom Lightbox
                if (question.mediaUrl != null &&
                    question.mediaUrl!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  QuestionMediaImage(
                    mediaUrl: question.mediaUrl!,
                    maxHeight: 205,
                    showBorder: true,
                    enableZoom: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsHeader(
    BuildContext context, {
    required bool isMultiple,
    required int selectedCount,
  }) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            isMultiple
                ? l10n.questionSelectAllCorrect
                : l10n.questionSelectSingleCorrect,
            style: AppTextStyles.h3.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryNavy,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: selectedCount > 0
              ? Container(
                  key: ValueKey<int>(selectedCount),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    l10n.questionSelectedCount(selectedCount),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildUnknownModeNotice(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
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
              context.l10n.questionUnknownModeNotice,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationErrorBanner(
    BuildContext context, {
    required Object? error,
    required VoidCallback onRetry,
  }) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.logoutBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _formatVerificationError(l10n, error),
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }

  Widget _buildActionControlsRow(
    BuildContext context, {
    required Question question,
    required Set<String> selectedOptions,
    required bool isChecking,
    required bool isUnknown,
  }) {
    final l10n = context.l10n;
    final canCheck =
        selectedOptions.isNotEmpty && !isChecking && !isUnknown;

    return Row(
      children: [
        Expanded(
          child: TactileScaleTap(
            onTap: canCheck
                ? () => _verifyQuestionAnswer(question, selectedOptions)
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 50,
              decoration: BoxDecoration(
                gradient: canCheck ? AppColors.primaryActionGradient : null,
                color: canCheck ? null : AppColors.border,
                borderRadius: BorderRadius.circular(14),
                boxShadow: canCheck
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: canCheck
                      ? () => _verifyQuestionAnswer(question, selectedOptions)
                      : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isChecking)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      else
                        Icon(
                          Icons.fact_check_outlined,
                          size: 20,
                          color: canCheck
                              ? Colors.white
                              : AppColors.textMuted,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        isChecking
                            ? l10n.questionChecking
                            : l10n.questionCheckAnswer,
                        style: AppTextStyles.button.copyWith(
                          color: canCheck
                              ? Colors.white
                              : AppColors.textMuted,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (selectedOptions.isNotEmpty && !isChecking) ...[
          const SizedBox(width: 10),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: () => _resetQuestionSelections(question),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n.questionResetSelections,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVerifiedFeedbackSection(
    BuildContext context, {
    required Question question,
    required bool isExamCorrect,
    required bool isMultiple,
    required String? explanation,
    required Question? nextQuestion,
  }) {
    final l10n = context.l10n;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isExamCorrect
                ? AppColors.box3Background
                : AppColors.logoutBackground,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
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
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (isExamCorrect ? AppColors.success : AppColors.error)
                          .withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isExamCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: isExamCorrect ? AppColors.success : AppColors.error,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isExamCorrect
                          ? l10n.questionResultCorrectTitle
                          : l10n.questionResultIncorrectTitle,
                      style: AppTextStyles.h3.copyWith(
                        color:
                            isExamCorrect ? AppColors.success : AppColors.error,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (explanation != null && explanation.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  explanation,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ] else if (!isExamCorrect) ...[
                const SizedBox(height: 8),
                Text(
                  isMultiple
                      ? l10n.questionMultipleHint
                      : l10n.questionSingleHint,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => ref
                      .read(questionCheckResultsProvider.notifier)
                      .reset(question.id),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.questionTryAgain),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            if (nextQuestion != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () =>
                        _navigateToQuestion(nextQuestion, forward: true),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(l10n.commonNext),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildPracticeNotice(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 16,
            color: AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.questionPracticeNotice,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textMuted,
                fontSize: 11.5,
                height: 1.38,
              ),
            ),
          ),
        ],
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

class _HeaderIconSurface extends StatelessWidget {
  const _HeaderIconSurface({
    required this.child,
    required this.tooltip,
    required this.onTap,
    this.backgroundColor = AppColors.surfaceVariant,
    this.borderColor = AppColors.border,
  });

  final Widget child;
  final String tooltip;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: borderColor),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ReviewedTogglePill extends StatelessWidget {
  const _ReviewedTogglePill({
    required this.isReviewed,
    required this.label,
    required this.onTap,
  });

  final bool isReviewed;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isReviewed ? AppColors.box3Background : AppColors.surface,
      borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            border: Border.all(
              color: isReviewed ? AppColors.success : AppColors.border,
              width: isReviewed ? 1.2 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isReviewed
                    ? Icons.verified_rounded
                    : Icons.check_circle_outline_rounded,
                size: 12.5,
                color:
                    isReviewed ? AppColors.success : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10.5,
                  color:
                      isReviewed ? AppColors.success : AppColors.textSecondary,
                  fontWeight: isReviewed ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TranslationTogglePill extends StatelessWidget {
  const _TranslationTogglePill({
    required this.isOriginalForced,
    required this.label,
    required this.onTap,
  });

  final bool isOriginalForced;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySubtle,
      borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      child: InkWell(
        key: const Key('toggle_translation_button'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOriginalForced
                    ? Icons.translate_rounded
                    : Icons.description_outlined,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionChoiceCard extends StatelessWidget {
  const _OptionChoiceCard({
    required this.text,
    required this.secondaryText,
    required this.isMultiple,
    required this.isSelected,
    required this.isChecked,
    required this.isCorrectOption,
    required this.isIncorrectSelection,
    required this.disabled,
    required this.correctLabel,
    required this.incorrectLabel,
    required this.onTap,
  });

  final String text;
  final String? secondaryText;
  final bool isMultiple;
  final bool isSelected;
  final bool isChecked;
  final bool isCorrectOption;
  final bool isIncorrectSelection;
  final bool disabled;
  final String correctLabel;
  final String incorrectLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color borderColor = isSelected ? AppColors.primary : AppColors.border;
    Color backgroundColor =
        isSelected ? AppColors.primarySubtle : AppColors.surface;
    double borderWidth = isSelected ? 1.6 : 1.0;

    if (isChecked) {
      if (isCorrectOption) {
        borderColor = AppColors.success;
        backgroundColor = AppColors.box3Background;
        borderWidth = 1.6;
      } else if (isIncorrectSelection) {
        borderColor = AppColors.error;
        backgroundColor = AppColors.logoutBackground;
        borderWidth = 1.6;
      } else {
        borderColor = AppColors.border.withValues(alpha: 0.7);
        backgroundColor = AppColors.surface;
        borderWidth = 1.0;
      }
    }

    final Color indicatorFill = isChecked
        ? (isCorrectOption
              ? AppColors.success
              : (isIncorrectSelection ? AppColors.error : Colors.transparent))
        : (isSelected ? AppColors.primary : Colors.transparent);

    final Color indicatorBorder = isChecked
        ? (isCorrectOption
              ? AppColors.success
              : (isIncorrectSelection ? AppColors.error : AppColors.textMuted))
        : (isSelected ? AppColors.primary : AppColors.textMuted);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TactileScaleTap(
        onTap: disabled ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : const Color.fromRGBO(15, 23, 42, 0.035),
                blurRadius: isSelected ? 12 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: disabled ? null : onTap,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 23,
                      height: 23,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        shape: isMultiple ? BoxShape.rectangle : BoxShape.circle,
                        borderRadius:
                            isMultiple ? BorderRadius.circular(6) : null,
                        color: indicatorFill,
                        border: Border.all(color: indicatorBorder, width: 2),
                      ),
                      child: isChecked
                          ? (isCorrectOption
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  )
                                : (isIncorrectSelection
                                      ? const Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        )
                                      : null))
                          : (isSelected
                                ? Icon(
                                    isMultiple
                                        ? Icons.check_rounded
                                        : Icons.circle,
                                    size: isMultiple ? 15 : 10,
                                    color: Colors.white,
                                  )
                                : null),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14.5,
                              height: 1.38,
                              color: isChecked
                                  ? (isCorrectOption
                                        ? AppColors.primaryNavy
                                        : (isIncorrectSelection
                                              ? AppColors.error
                                              : AppColors.textSecondary))
                                  : (isSelected
                                        ? AppColors.primaryDark
                                        : AppColors.primaryNavy),
                              fontWeight: isSelected || isCorrectOption
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          if (secondaryText != null &&
                              secondaryText!.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              secondaryText!,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                          if (isCorrectOption) ...[
                            const SizedBox(height: 8),
                            _OptionStatusBadge(
                              icon: Icons.check_circle_rounded,
                              label: correctLabel,
                              color: AppColors.success,
                            ),
                          ] else if (isIncorrectSelection) ...[
                            const SizedBox(height: 8),
                            _OptionStatusBadge(
                              icon: Icons.cancel_rounded,
                              label: incorrectLabel,
                              color: AppColors.error,
                            ),
                          ],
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
    );
  }
}

class _OptionStatusBadge extends StatelessWidget {
  const _OptionStatusBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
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
            const SizedBox(width: 3.5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 10.5,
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
    required this.isLeftEdge,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool isLeftEdge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = isLeftEdge
        ? const BorderRadius.horizontal(right: Radius.circular(16))
        : const BorderRadius.horizontal(left: Radius.circular(16));

    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.96),
          borderRadius: borderRadius,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.24),
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 23, 42, 0.12),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: SizedBox(
              width: 24,
              height: 56,
              child: Center(
                child: Icon(icon, size: 22, color: AppColors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
