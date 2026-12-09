import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/motion_widgets.dart';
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

            // Unified Dark-Glass Learning Studio Hero Cockpit
            StaggeredEntrance(
              index: 0,
              child: _buildStudioHeroCockpit(
                context,
                selectedClass: selectedClass,
                classesAsync: classesAsync,
                units: unitsAsync.value ?? const <LearningUnit>[],
                questionsCount: questionsCount,
                resumeState: resumeState,
              ),
            ),
            const SizedBox(height: 12),

            // View Switcher (Questions vs Topics vs Bookmarks)
            StaggeredEntrance(
              index: 1,
              child: _buildViewSwitcher(
                context,
                activeView: effectiveView,
                questionCount: questionsCount,
                unitCount: unitsCount,
                bookmarkCount: bookmarksCount,
              ),
            ),
            const SizedBox(height: 12),

            // Active View Body with crisp cross-fade & subtle slide transition
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey<_LearningViewMode>(effectiveView),
                child: effectiveView == _LearningViewMode.questions
                    ? _buildQuestionsSection(
                        context,
                        selectedClass,
                        questionsAsync,
                      )
                    : (effectiveView == _LearningViewMode.topics
                          ? unitsAsync.when(
                              data: (units) => _buildUnitsList(context, units),
                              loading: () => const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              ),
                              error: (err, _) => _buildErrorCard(
                                context,
                                selectedClass,
                                err.toString(),
                              ),
                            )
                          : _buildBookmarksSection(context, bookmarksAsync)),
              ),
            ),
            const SizedBox(height: AppConstants.spacing2xl),
          ],
        ),
      ),
    );
  }

  Widget _buildStudioHeroCockpit(
    BuildContext context, {
    required String selectedClass,
    required AsyncValue classesAsync,
    required List<LearningUnit> units,
    required int questionsCount,
    required ResumeLearningState? resumeState,
  }) {
    final l10n = context.l10n;
    final totalUnitQuestions = units.fold<int>(
      0,
      (sum, u) => sum + u.totalQuestions,
    );
    final totalExamReady = units.fold<int>(
      0,
      (sum, u) => sum + u.examReadyCount,
    );
    final readinessFraction = totalUnitQuestions > 0
        ? (totalExamReady / totalUnitQuestions).clamp(0.0, 1.0)
        : 0.0;
    final readinessPct = (readinessFraction * 100).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.heroDarkGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -36,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentTeal.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Brand icon + Title + Mini Circular Mastery Ring
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/app_logo.png',
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.learningHeaderTitle,
                              style: AppTextStyles.h3.copyWith(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              questionsCount > 0
                                  ? '$selectedClass · ${l10n.learningQuestionsCountBadge(questionsCount)}'
                                  : l10n.learningClassLabel(selectedClass),
                              style: AppTextStyles.caption.copyWith(
                                color: const Color(0xFF93C5FD),
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedReadinessRing(
                        progress: readinessFraction,
                        centerLabel: '$readinessPct%',
                        size: 46,
                        strokeWidth: 4.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Quick Question Jump Search Bar
                  QuestionSearchBar(
                    isLoading: _isSearching,
                    darkSurface: true,
                    onSearch: _handleQuestionSearch,
                  ),
                  const SizedBox(height: 10),

                  // Integrated Driving Class Selector Tabs (GW / B)
                  classesAsync.when(
                    data: (classes) => ClassSelectorTabs(
                      classes: classes,
                      selectedClassCode: selectedClass,
                      darkSurface: true,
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
                      height: 40,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    error: (e, _) => Text(
                      l10n.learningFailedToLoadClasses(e.toString()),
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFFFCA5A5),
                      ),
                    ),
                  ),

                  // Integrated Resume Learning Banner inside Hero Cockpit
                  if (resumeState != null &&
                      resumeState.lastQuestionNumber != null) ...[
                    const SizedBox(height: 10),
                    _buildResumeLearningBanner(context, resumeState),
                  ],
                ],
              ),
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF38BDF8).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFF7DD3FC).withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: AppColors.primaryDark,
              size: 18,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.dashboardContinueLearning,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
                Text(
                  context.l10n.learningContinueBannerQuestion(
                    resumeState.lastQuestionNumber!,
                    resumeState.lastModuleCode,
                  ),
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFFBAE6FD),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TactileScaleTap(
            onTap: () {
              if (resumeState.lastQuestionNumber != null) {
                context.push(
                  '/learning/question/${resumeState.lastQuestionNumber}?id=${resumeState.lastQuestionId}',
                  extra: resumeState.lastQuestionId,
                );
              }
            },
            pressedScale: 0.95,
            enableHaptics: true,
            child: ElevatedButton(
              onPressed: () {
                if (resumeState.lastQuestionNumber != null) {
                  context.push(
                    '/learning/question/${resumeState.lastQuestionNumber}?id=${resumeState.lastQuestionId}',
                    extra: resumeState.lastQuestionId,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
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
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4.5),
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
    return TactileScaleTap(
      onTap: onTap,
      pressedScale: 0.97,
      enableHaptics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 210),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryActionGradient : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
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
                  size: 13.5,
                  color: isSelected ? Colors.white : AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 10.8,
                  ),
                  maxLines: 1,
                ),
              ],
            ),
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

    final statusGradient = switch (progress?.studyStatus) {
      StudyStatus.reviewed => AppColors.emeraldGradient,
      StudyStatus.inProgress => AppColors.streakAmberGradient,
      StudyStatus.viewed => AppColors.primaryActionGradient,
      null => LinearGradient(
        colors: [
          AppColors.border,
          AppColors.border.withValues(alpha: 0.6),
        ],
      ),
    };

    return TactileScaleTap(
      onTap: () {
        context.push(
          '/learning/question/${question.questionNumber}',
          extra: question,
        );
      },
      pressedScale: 0.985,
      enableHaptics: true,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selectedOptions.isNotEmpty
                ? AppColors.primary.withValues(alpha: 0.30)
                : AppColors.border,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(15, 23, 42, 0.05),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.push(
                  '/learning/question/${question.questionNumber}',
                  extra: question,
                );
              },
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4.5,
                      decoration: BoxDecoration(gradient: statusGradient),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 13, 13, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Vibrant Question Number Pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryActionGradient,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.22,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '#${question.questionNumber}',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),

                            // Driving Class Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                question.drivingClassId,
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),

                            // Study Status Pill
                            if (progress != null)
                              statusPillBuilder(progress.studyStatus),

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
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(4.5),
                                decoration: BoxDecoration(
                                  color: isBookmarked
                                      ? const Color(0xFFFEF3C7)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  isBookmarked
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  size: 18,
                                  color: isBookmarked
                                      ? const Color(0xFFD97706)
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),

                            // Selection mode chip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isMultiple
                                    ? AppColors.primarySubtle
                                    : AppColors.box3Background,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isMultiple
                                        ? Icons.check_box_outlined
                                        : Icons.radio_button_checked,
                                    size: 11.5,
                                    color: isMultiple
                                        ? AppColors.primary
                                        : AppColors.success,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    isMultiple
                                        ? l10n.learningMultiBadge
                                        : l10n.learningSingleBadge,
                                    style: AppTextStyles.caption.copyWith(
                                      color: isMultiple
                                          ? AppColors.primary
                                          : AppColors.success,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 9.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),

                        // Unified single-row Topic & Translation strip
                        if ((question.topic != null &&
                                question.topic!.isNotEmpty) ||
                            (question.subTopic != null &&
                                question.subTopic!.isNotEmpty) ||
                            translationAsync.isLoading ||
                            translationBundle != null) ...[
                          const SizedBox(height: 8),
                          Builder(
                            builder: (context) {
                              final localizedTopic =
                                  (question.topic != null &&
                                      question.topic!.isNotEmpty)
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

                              return Row(
                                children: [
                                  if (topicLabel != null &&
                                      topicLabel.isNotEmpty)
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.local_offer_outlined,
                                              size: 11,
                                              color: AppColors.textMuted,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                topicLabel,
                                                style: AppTextStyles.caption
                                                    .copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (translationAsync.isLoading ||
                                      translationBundle != null) ...[
                                    if (topicLabel != null &&
                                        topicLabel.isNotEmpty)
                                      const SizedBox(width: 6),
                                    if (translationAsync.isLoading)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primarySubtle,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                                              .read(
                                                questionShowOriginalMapProvider
                                                    .notifier,
                                              )
                                              .toggle(question.id);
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
                                            border: Border.all(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.5),
                                              width: 0.9,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.translate_rounded,
                                                size: 11,
                                                color: AppColors.primaryDark,
                                              ),
                                              const SizedBox(width: 3.5),
                                              Text(
                                                localized.isOriginalForced
                                                    ? l10n
                                                          .questionShowTranslationEn
                                                    : l10n.questionShowOriginalDe,
                                                style: AppTextStyles.caption
                                                    .copyWith(
                                                      color:
                                                          AppColors.primaryDark,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 10),

                        // Question Text
                        Text(
                          '#${question.questionNumber}: ${localized.questionText}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            height: 1.38,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        // Interactive Study-Deck Choice Chips
                        if (question.options.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Column(
                            children: question.options.asMap().entries.map((
                              entry,
                            ) {
                              final idx = entry.key;
                              final option = entry.value;
                              final isSelected = selectedOptions.contains(
                                option.id,
                              );
                              final letterLabel = String.fromCharCode(65 + idx);
                              final localizedOpt =
                                  QuestionLocalizationResolver.resolveOption(
                                    option: option,
                                    language: currentLanguage,
                                    question: question,
                                    dynamicTranslatedText:
                                        translationBundle?.options[option.id],
                                    forceOriginal: forceOriginal,
                                  );

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: TactileScaleTap(
                                  onTap: () {
                                    ref
                                        .read(
                                          questionStudySelectionProvider
                                              .notifier,
                                        )
                                        .toggleOption(
                                          question.id,
                                          option.id,
                                          question.selectionMode,
                                          moduleCode: question.drivingClassId,
                                          topic: question.topic,
                                          questionNumber:
                                              question.questionNumber,
                                        );
                                  },
                                  pressedScale: 0.985,
                                  enableHaptics: true,
                                  child: InkWell(
                                    onTap: () {
                                      ref
                                          .read(
                                            questionStudySelectionProvider
                                                .notifier,
                                          )
                                          .toggleOption(
                                            question.id,
                                            option.id,
                                            question.selectionMode,
                                            moduleCode: question.drivingClassId,
                                            topic: question.topic,
                                            questionNumber:
                                                question.questionNumber,
                                          );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 190,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.primarySubtle
                                            : AppColors.surfaceVariant
                                                  .withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.border.withValues(
                                                  alpha: 0.85,
                                                ),
                                          width: isSelected ? 1.5 : 1,
                                        ),
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withValues(alpha: 0.10),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 190,
                                            ),
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              gradient: isSelected
                                                  ? AppColors
                                                        .primaryActionGradient
                                                  : null,
                                              color: isSelected
                                                  ? null
                                                  : Colors.white,
                                              borderRadius: isMultiple
                                                  ? BorderRadius.circular(7)
                                                  : BorderRadius.circular(999),
                                              border: isSelected
                                                  ? null
                                                  : Border.all(
                                                      color: AppColors.border,
                                                      width: 1.2,
                                                    ),
                                            ),
                                            child: Center(
                                              child: isSelected
                                                  ? const Icon(
                                                      Icons.check_rounded,
                                                      size: 14,
                                                      color: Colors.white,
                                                    )
                                                  : Text(
                                                      letterLabel,
                                                      style: AppTextStyles
                                                          .caption
                                                          .copyWith(
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            fontSize: 11,
                                                            color: AppColors
                                                                .textSecondary,
                                                          ),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  localizedOpt.text,
                                                  style: AppTextStyles.caption
                                                      .copyWith(
                                                        color: isSelected
                                                            ? AppColors
                                                                  .primaryDark
                                                            : AppColors
                                                                  .textPrimary,
                                                        fontWeight: isSelected
                                                            ? FontWeight.w700
                                                            : FontWeight.w500,
                                                        fontSize: 12.5,
                                                        height: 1.32,
                                                      ),
                                                ),
                                                if (localizedOpt.secondaryText !=
                                                        null &&
                                                    localizedOpt
                                                        .secondaryText!
                                                        .isNotEmpty) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    localizedOpt.secondaryText!,
                                                    style: AppTextStyles.caption
                                                        .copyWith(
                                                          color: AppColors
                                                              .textSecondary,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          fontSize: 11,
                                                          height: 1.25,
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
                                ),
                              );
                            }).toList(),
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
