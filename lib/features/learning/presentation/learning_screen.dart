import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../localization/data/on_device_translation_service.dart';
import '../../localization/domain/app_language.dart';
import '../../localization/presentation/language_providers.dart';
import '../../localization/presentation/translation_providers.dart';
import '../../progress/domain/question_bookmark.dart';
import '../../progress/domain/resume_learning_state.dart';
import '../../progress/domain/student_question_progress.dart';
import '../../progress/presentation/progress_providers.dart';
import '../data/backend_learning_repository.dart';
import '../data/firestore_learning_repository.dart';
import '../domain/learning_unit.dart';
import '../domain/question.dart';
import '../domain/question_localization_resolver.dart';
import '../domain/topic_localization_resolver.dart';
import 'learning_providers.dart';
import 'widgets/class_selector_tabs.dart';
import 'widgets/learning_unit_card.dart';
import 'widgets/question_search_bar.dart';

enum _LearningViewMode { questions, topics, bookmarks }

/// Mobile-first Learning Overview Screen replicating the Powerdrive Learning layout.
/// Connected to live Cloud Firestore Austrian driving theory catalogue (42 GW / 32 B).
/// Includes Phase 12 student progress pills, bookmarks list, and continue learning checkpoint.
class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({super.key});

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  bool _isSearching = false;
  _LearningViewMode? _activeView;
  String? _selectedTopicFilter;
  int? _selectedTopicFilterId;
  int _currentPage = 1;
  static const int _pageSize = 25;

  Future<void> _handleQuestionSearch(int questionNumber) async {
    setState(() {
      _isSearching = true;
    });

    try {
      final repo = ref.read(learningRepositoryProvider);
      final currentClass = ref.read(selectedLearningClassProvider);
      final question = await repo.getQuestionByNumber(
        questionNumber,
        drivingClassId: currentClass,
      );

      if (!mounted) return;

      if (question != null) {
        context.push('/learning/question/$questionNumber', extra: question);
      } else {
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.learningQuestionNotFound(questionNumber)),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: l10n.commonOk,
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedClass = ref.watch(selectedLearningClassProvider);
    final isDemoMode = ref.watch(isDemoModeProvider);
    final repo = ref.watch(learningRepositoryProvider);
    final isLiveBackend = repo is FirestoreLearningRepository || repo is BackendLearningRepository;

    final classesAsync = ref.watch(drivingClassesProvider);
    final unitsAsync = ref.watch(learningUnitsProvider(selectedClass));
    final questionsAsync = ref.watch(classQuestionsProvider(selectedClass));
    final bookmarksAsync = ref.watch(bookmarksListProvider);
    final resumeStateAsync = ref.watch(resumeLearningStateProvider);

    final effectiveView =
        _activeView ??
        (isLiveBackend
            ? _LearningViewMode.questions
            : _LearningViewMode.topics);

    final questionsCount = questionsAsync.value?.length ?? 0;
    final unitsCount = unitsAsync.value?.length ?? 0;
    final bookmarksCount = bookmarksAsync.value?.length ?? 0;
    final resumeState = resumeStateAsync.value;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(drivingClassesProvider);
        ref.invalidate(learningUnitsProvider(selectedClass));
        ref.invalidate(classQuestionsProvider(selectedClass));
        ref.invalidate(bookmarksListProvider);
        ref.invalidate(resumeLearningStateProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingBase,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDemoMode) ...[
              _buildCatalogBanner(isDemoMode, isLiveBackend),
              const SizedBox(height: 8),
            ],

            // Compact Header and Question Search Box
            AppCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              borderRadius: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 18,
                          height: 18,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Text('📘', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          context.l10n.learningHeaderTitle,
                          style: AppTextStyles.h3.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Question search bar
                  QuestionSearchBar(
                    isLoading: _isSearching,
                    onSearch: _handleQuestionSearch,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Class selector tabs (GW, B)
            classesAsync.when(
              data: (classes) => ClassSelectorTabs(
                classes: classes,
                selectedClassCode: selectedClass,
                onClassSelected: (code) {
                  setState(() {
                    _selectedTopicFilter = null;
                    _selectedTopicFilterId = null;
                    _currentPage = 1;
                  });
                  ref
                      .read(selectedLearningClassProvider.notifier)
                      .selectClass(code);
                },
              ),
              loading: () => const SizedBox(
                height: 44,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (e, _) =>
                  Text(context.l10n.learningFailedToLoadClasses(e.toString())),
            ),
            const SizedBox(height: 10),

            // Resume Learning Banner (if active checkpoint exists)
            if (resumeState != null &&
                resumeState.lastQuestionNumber != null) ...[
              _buildResumeLearningBanner(context, resumeState),
              const SizedBox(height: 10),
            ],

            // View Switcher (Questions vs Topics vs Bookmarks)
            _buildViewSwitcher(
              context,
              activeView: effectiveView,
              questionCount: questionsCount,
              unitCount: unitsCount,
              bookmarkCount: bookmarksCount,
            ),
            const SizedBox(height: 10),

            // Active View Body
            if (effectiveView == _LearningViewMode.questions) ...[
              _buildQuestionsSection(context, selectedClass, questionsAsync),
            ] else if (effectiveView == _LearningViewMode.topics) ...[
              unitsAsync.when(
                data: (units) => _buildUnitsList(context, units),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
                error: (err, _) =>
                    _buildErrorCard(context, selectedClass, err.toString()),
              ),
            ] else ...[
              _buildBookmarksSection(context, bookmarksAsync),
            ],
            const SizedBox(height: AppConstants.spacing2xl),
          ],
        ),
      ),
    );
  }

  Widget _buildResumeLearningBanner(
    BuildContext context,
    ResumeLearningState resumeState,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.play_circle_fill_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.dashboardContinueLearning,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
                Text(
                  context.l10n.learningContinueBannerQuestion(
                    resumeState.lastQuestionNumber!,
                    resumeState.lastModuleCode,
                  ),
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
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              if (resumeState.lastQuestionNumber != null) {
                context.push(
                  '/learning/question/${resumeState.lastQuestionNumber}?id=${resumeState.lastQuestionId}',
                  extra: resumeState.lastQuestionId,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
              ),
            ),
            child: Text(
              context.l10n.commonResume,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogBanner(bool isDemoMode, bool isLiveBackend) {
    if (isLiveBackend && !isDemoMode) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.box3Background,
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_done_rounded,
              size: 14,
              color: AppColors.success,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                context.l10n.learningLiveBanner,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.info_outline, size: 13, color: AppColors.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              context.l10n.learningDemoBanner,
              style: AppTextStyles.label.copyWith(
                color: AppColors.primaryDark,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewSwitcher(
    BuildContext context, {
    required _LearningViewMode activeView,
    required int questionCount,
    required int unitCount,
    required int bookmarkCount,
  }) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildSwitcherTab(
              title: l10n.learningTabQuestions(questionCount),
              icon: Icons.format_list_bulleted_rounded,
              isSelected: activeView == _LearningViewMode.questions,
              onTap: () {
                setState(() {
                  _activeView = _LearningViewMode.questions;
                });
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSwitcherTab(
              title: l10n.learningTabTopics(unitCount),
              icon: Icons.grid_view_rounded,
              isSelected: activeView == _LearningViewMode.topics,
              onTap: () {
                setState(() {
                  _activeView = _LearningViewMode.topics;
                });
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSwitcherTab(
              title: l10n.learningTabBookmarks(bookmarkCount),
              icon: Icons.bookmark_rounded,
              isSelected: activeView == _LearningViewMode.bookmarks,
              onTap: () {
                setState(() {
                  _activeView = _LearningViewMode.bookmarks;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitcherTab({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 3),
              Text(
                title,
                style: AppTextStyles.label.copyWith(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 10.5,
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitsList(BuildContext context, List<LearningUnit> units) {
    if (units.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 40,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.learningNoUnitsAvailable,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: units.length,
      separatorBuilder: (context, index) {
        final currentCat = units[index].categoryName.trim().toLowerCase();
        final nextCat = (index + 1 < units.length)
            ? units[index + 1].categoryName.trim().toLowerCase()
            : '';
        return SizedBox(
          height: currentCat == nextCat
              ? AppConstants.spacingSm
              : AppConstants.spacingBase,
        );
      },
      itemBuilder: (context, index) {
        final unit = units[index];
        final showCategoryHeader =
            index == 0 ||
            unit.categoryName.trim().toLowerCase() !=
                units[index - 1].categoryName.trim().toLowerCase();
        return LearningUnitCard(
          unit: unit,
          showCategoryHeader: showCategoryHeader,
          onTap: () {
            setState(() {
              _selectedTopicFilterId = unit.topicId;
              _selectedTopicFilter = unit.title;
              _currentPage = 1;
              _activeView = _LearningViewMode.questions;
            });
          },
        );
      },
    );
  }

  Widget _buildBookmarksSection(
    BuildContext context,
    AsyncValue<List<QuestionBookmark>> bookmarksAsync,
  ) {
    return bookmarksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      ),
      error: (err, _) => Container(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        decoration: BoxDecoration(
          color: AppColors.logoutBackground,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 24),
            const SizedBox(height: 8),
            Text(context.l10n.learningFailedLoadBookmarks, style: AppTextStyles.h3),
            const SizedBox(height: 4),
            Text(
              err.toString(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    size: 44,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  Text(
                    context.l10n.learningNoBookmarksTitle,
                    style: AppTextStyles.h3.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.learningNoBookmarksSubtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.learningBookmarkedQuestionsHeader(
                    bookmarks.length,
                  ),
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                ),
                Text(
                  context.l10n.learningAcrossClasses,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookmarks.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppConstants.spacingSm),
              itemBuilder: (context, index) {
                final bookmark = bookmarks[index];
                return AppCard(
                  onTap: () {
                    if (bookmark.questionNumber != null) {
                      context.push(
                        '/learning/question/${bookmark.questionNumber}?id=${bookmark.questionId}',
                        extra: bookmark.questionId,
                      );
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (bookmark.questionNumber != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySubtle,
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusSm,
                                      ),
                                    ),
                                    child: Text(
                                      '#${bookmark.questionNumber}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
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
                                    bookmark.moduleCode,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                if (bookmark.topic != null &&
                                    bookmark.topic!.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      TopicLocalizationResolver.resolveTopicName(
                                        bookmark.topic,
                                        language: ref.watch(
                                          languagePreferenceProvider,
                                        ),
                                      ),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            _BookmarkQuestionText(
                              bookmark: bookmark,
                              fallbackTitle: context.l10n.questionTitle(
                                bookmark.questionNumber ?? 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.bookmark_remove_rounded,
                          color: Color(0xFFF59E0B),
                        ),
                        tooltip: context.l10n.removeBookmarkTooltip,
                        onPressed: () {
                          ref
                              .read(learningProgressRepositoryProvider)
                              .toggleBookmark(
                                questionId: bookmark.questionId,
                                moduleCode: bookmark.moduleCode,
                                topic: bookmark.topic,
                                questionNumber: bookmark.questionNumber,
                                questionText: bookmark.questionText,
                              );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuestionsSection(
    BuildContext context,
    String selectedClass,
    AsyncValue<List<Question>> questionsAsync,
  ) {
    final l10n = context.l10n;
    return questionsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      ),
      error: (err, _) =>
          _buildQuestionsErrorCard(context, selectedClass, err.toString()),
      data: (questions) {
        final currentLanguage = ref.watch(languagePreferenceProvider);
        final filteredQuestions = (_selectedTopicFilterId == null &&
                _selectedTopicFilter == null)
            ? questions
            : questions.where((q) {
                if (_selectedTopicFilterId != null) {
                  final qTopicId =
                      q.topicId ??
                      TopicLocalizationResolver.inferTopicId(
                        subTopic: q.subTopic,
                        topic: q.topic,
                      );
                  return qTopicId == _selectedTopicFilterId;
                }
                final filterLower = _selectedTopicFilter!.trim().toLowerCase();
                final candidates = <String?>[
                  q.subTopic,
                  q.topic,
                  if (q.topic != null) _formatTopicTitle(q.topic!),
                  if (q.subTopic != null)
                    TopicLocalizationResolver.resolveSubTopic(
                      q.subTopic,
                      topicId: q.topicId,
                      fallbackTopic: q.topic,
                      language: currentLanguage,
                    ),
                  if (q.topic != null)
                    TopicLocalizationResolver.resolveTopicName(
                      q.topic,
                      topicId: q.topicId,
                      language: currentLanguage,
                    ),
                ];
                return candidates.any(
                  (c) => c != null && c.trim().toLowerCase() == filterLower,
                );
              }).toList();

        final activeFilterLabel =
            (_selectedTopicFilterId != null || _selectedTopicFilter != null)
            ? TopicLocalizationResolver.resolveSubTopic(
                _selectedTopicFilter,
                topicId: _selectedTopicFilterId,
                language: currentLanguage,
              )
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activeFilterLabel != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.filter_alt_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.learningFilteredByTopic(activeFilterLabel),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: l10n.clearFilterTooltip,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedTopicFilter = null;
                            _selectedTopicFilterId = null;
                            _currentPage = 1;
                          });
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.learningCategoryQuestionsHeader(selectedClass),
                    style: AppTextStyles.h3.copyWith(fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                  ),
                  child: Text(
                    l10n.learningQuestionsCountBadge(filteredQuestions.length),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            if (filteredQuestions.isEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingBase),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Center(
                  child: Text(
                    l10n.learningNoQuestionsFilter,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ] else ...[
              () {
                final totalFiltered = filteredQuestions.length;
                final totalPages = (totalFiltered / _pageSize).ceil().clamp(1, 9999);
                final safePage = _currentPage.clamp(1, totalPages);
                final startIndex = (safePage - 1) * _pageSize;
                final endIndex = (startIndex + _pageSize).clamp(0, totalFiltered);
                final pageItems = filteredQuestions.sublist(startIndex, endIndex);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pageItems.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppConstants.spacingSm),
                      itemBuilder: (context, index) {
                        final question = pageItems[index];
                        return _buildQuestionCard(context, question);
                      },
                    ),
                    if (totalPages > 1) ...[
                      const SizedBox(height: AppConstants.spacingMd),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton.icon(
                              onPressed: safePage > 1
                                  ? () {
                                      setState(() {
                                        _currentPage = safePage - 1;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.arrow_back, size: 14),
                              label: Text(l10n.commonPrevious),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                textStyle: const TextStyle(fontSize: 11),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                l10n.learningPaginationLabel(
                                  safePage,
                                  totalPages,
                                  startIndex + 1,
                                  endIndex,
                                  totalFiltered,
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: safePage < totalPages
                                  ? () {
                                      setState(() {
                                        _currentPage = safePage + 1;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.arrow_forward, size: 14),
                              label: Text(l10n.commonNext),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                textStyle: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              }(),
            ],
          ],
        );
      },
    );
  }

  Widget _buildQuestionCard(BuildContext context, Question question) {
    return _LocalizedQuestionCard(
      question: question,
      formatTopicTitle: _formatTopicTitle,
      statusPillBuilder: (status) => _buildStatusPill(context, status),
    );
  }

  Widget _buildStatusPill(BuildContext context, StudyStatus status) {
    final l10n = context.l10n;
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case StudyStatus.reviewed:
        bg = AppColors.box3Background;
        fg = AppColors.success;
        label = l10n.learningStatusReviewed;
        icon = Icons.check_circle_rounded;
        break;
      case StudyStatus.inProgress:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = l10n.learningStatusInProgress;
        icon = Icons.edit_note_rounded;
        break;
      case StudyStatus.viewed:
        bg = AppColors.primarySubtle;
        fg = AppColors.primary;
        label = l10n.learningStatusViewed;
        icon = Icons.visibility_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: fg),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsErrorCard(
    BuildContext context,
    String currentClass,
    String error,
  ) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      decoration: BoxDecoration(
        color: AppColors.logoutBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.learningFailedLoadQuestions,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(classQuestionsProvider(currentClass));
            },
            icon: const Icon(Icons.refresh, size: 16),
            label: Text(l10n.commonRetry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    String currentClass,
    String error,
  ) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingBase),
      decoration: BoxDecoration(
        color: AppColors.logoutBackground,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.learningFailedLoadUnits,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(learningUnitsProvider(currentClass));
            },
            icon: const Icon(Icons.refresh, size: 16),
            label: Text(l10n.commonRetry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTopicTitle(String topicKey) {
    return topicKey
        .split('_')
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
  }
}

/// Question card in [LearningScreen] with full bilingual + ML Kit translation support.
class _LocalizedQuestionCard extends ConsumerWidget {
  const _LocalizedQuestionCard({
    required this.question,
    required this.formatTopicTitle,
    required this.statusPillBuilder,
  });

  final Question question;
  final String Function(String) formatTopicTitle;
  final Widget Function(StudyStatus) statusPillBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final forceOriginal = ref.watch(questionShowOriginalProvider(question.id));
    final hasOfficialEnglish =
        QuestionLocalizationResolver.hasGenuineEnglishTranslation(question);
    final translationAsync =
        (currentLanguage == AppLanguage.english && !hasOfficialEnglish)
            ? ref.watch(questionDynamicTranslationProvider(question))
            : const AsyncValue<QuestionTranslationBundle?>.data(null);
    final translationBundle = translationAsync.asData?.value;

    final localized = QuestionLocalizationResolver.resolveQuestion(
      question: question,
      language: currentLanguage,
      dynamicTranslatedText: translationBundle?.questionText,
      forceOriginal: forceOriginal,
    );

    final isMultiple = question.selectionMode == QuestionSelectionMode.multiple;
    final selectedOptions = ref.watch(
      questionSelectedOptionsProvider(question.id),
    );
    final progress = ref.watch(singleQuestionProgressProvider(question.id));
    final isBookmarked = ref.watch(isQuestionBookmarkedProvider(question.id));

    return AppCard(
      onTap: () {
        context.push(
          '/learning/question/${question.questionNumber}',
          extra: question,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Question Number Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Text(
                  '#${question.questionNumber}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Driving Class Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  question.drivingClassId,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Study Status Pill
              if (progress != null) statusPillBuilder(progress.studyStatus),

              const Spacer(),

              // Bookmark icon button
              InkWell(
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
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: isBookmarked
                        ? const Color(0xFFF59E0B)
                        : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Selection mode chip
              Icon(
                isMultiple
                    ? Icons.check_box_outlined
                    : Icons.radio_button_checked,
                size: 13,
                color: isMultiple ? AppColors.primary : AppColors.success,
              ),
              const SizedBox(width: 3),
              Text(
                isMultiple
                    ? l10n.learningMultiBadge
                    : l10n.learningSingleBadge,
                style: AppTextStyles.caption.copyWith(
                  color: isMultiple ? AppColors.primary : AppColors.success,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),

          // Topic & Translation metadata strip
          if ((question.topic != null && question.topic!.isNotEmpty) ||
              (question.subTopic != null && question.subTopic!.isNotEmpty) ||
              translationAsync.isLoading ||
              translationBundle != null) ...[
            const SizedBox(height: 6),
            Builder(
              builder: (context) {
                final localizedTopic =
                    (question.topic != null && question.topic!.isNotEmpty)
                    ? TopicLocalizationResolver.resolveCategory(
                        question.topic,
                        topicId: question.topicId,
                        language: currentLanguage,
                      )
                    : null;
                final localizedSubTopic =
                    (question.subTopic != null &&
                        question.subTopic!.trim().isNotEmpty)
                    ? TopicLocalizationResolver.resolveSubTopic(
                        question.subTopic,
                        topicId: question.topicId,
                        fallbackTopic: question.topic,
                        language: currentLanguage,
                      )
                    : null;
                final topicLabel =
                    localizedSubTopic != null &&
                        localizedTopic != null &&
                        localizedSubTopic.toLowerCase() !=
                            localizedTopic.toLowerCase()
                    ? '$localizedTopic · $localizedSubTopic'
                    : (localizedSubTopic ?? localizedTopic);

                return Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (topicLabel != null && topicLabel.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSm,
                          ),
                        ),
                        child: Text(
                          topicLabel,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                if (translationAsync.isLoading)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      l10n.questionTranslatingOnDevice,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                else if (translationBundle != null)
                  InkWell(
                    onTap: () {
                      ref
                          .read(questionShowOriginalMapProvider.notifier)
                          .toggle(question.id);
                    },
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        border: Border.all(color: AppColors.primary, width: 0.8),
                      ),
                      child: Text(
                        localized.isOriginalForced
                            ? l10n.questionShowTranslationEn
                            : l10n.questionShowOriginalDe,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            );
              },
            ),
          ],
          const SizedBox(height: 8),

          // Question Text
          Text(
            '#${question.questionNumber}: ${localized.questionText}',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              height: 1.35,
              color: AppColors.textPrimary,
            ),
          ),

          // Options List Display
          if (question.options.isNotEmpty) ...[
            const SizedBox(height: 8),
            Column(
              children: question.options.asMap().entries.map((entry) {
                final idx = entry.key;
                final option = entry.value;
                final isSelected = selectedOptions.contains(option.id);
                final letterLabel = String.fromCharCode(65 + idx);
                final localizedOpt = QuestionLocalizationResolver.resolveOption(
                  option: option,
                  language: currentLanguage,
                  question: question,
                  dynamicTranslatedText: translationBundle?.options[option.id],
                  forceOriginal: forceOriginal,
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () {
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
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primarySubtle
                            : AppColors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border.withValues(alpha: 0.6),
                          width: isSelected ? 1.2 : 0.8,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isMultiple
                                ? (isSelected
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank)
                                : (isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked),
                            size: 15,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$letterLabel. ',
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localizedOpt.text,
                                  style: AppTextStyles.caption.copyWith(
                                    color: isSelected
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                                if (localizedOpt.secondaryText != null &&
                                    localizedOpt.secondaryText!.isNotEmpty) ...[
                                  const SizedBox(height: 1),
                                  Text(
                                    localizedOpt.secondaryText!,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontStyle: FontStyle.italic,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Renders bookmarked question text using active language & ML Kit fallback when available.
class _BookmarkQuestionText extends ConsumerWidget {
  const _BookmarkQuestionText({
    required this.bookmark,
    required this.fallbackTitle,
  });

  final QuestionBookmark bookmark;
  final String fallbackTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final questions =
        ref.watch(classQuestionsProvider(bookmark.moduleCode)).value ??
        const <Question>[];
    Question? matched;
    for (final q in questions) {
      if (q.id == bookmark.questionId) {
        matched = q;
        break;
      }
    }

    String displayText = bookmark.questionText ?? fallbackTitle;
    if (matched != null) {
      final hasOfficialEnglish =
          QuestionLocalizationResolver.hasGenuineEnglishTranslation(matched);
      final translationAsync =
          (currentLanguage == AppLanguage.english && !hasOfficialEnglish)
              ? ref.watch(questionDynamicTranslationProvider(matched))
              : const AsyncValue<QuestionTranslationBundle?>.data(null);
      final localized = QuestionLocalizationResolver.resolveQuestion(
        question: matched,
        language: currentLanguage,
        dynamicTranslatedText: translationAsync.asData?.value?.questionText,
      );
      displayText = localized.questionText;
    }

    return Text(
      displayText,
      style: AppTextStyles.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
