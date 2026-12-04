import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../progress/domain/student_question_progress.dart';
import '../../progress/presentation/progress_providers.dart';
import '../data/backend_learning_repository.dart';
import '../data/firestore_learning_repository.dart';
import '../data/learning_repository.dart';
import '../data/mock_learning_repository.dart';
import '../domain/driving_class.dart';
import '../domain/learning_unit.dart';
import '../domain/question.dart';
import '../domain/question_check_result.dart';
import '../domain/topic_localization_resolver.dart';

/// Provider exposing the mock learning repository instance.
final mockLearningRepositoryProvider = Provider<MockLearningRepository>((ref) {
  return MockLearningRepository();
});

/// Provider exposing the Firestore learning repository instance.
final firestoreLearningRepositoryProvider =
    Provider<FirestoreLearningRepository>((ref) {
      return FirestoreLearningRepository();
    });

/// Provider exposing the Node.js backend learning repository instance.
final backendLearningRepositoryProvider =
    Provider<BackendLearningRepository>((ref) {
      final client = ref.watch(apiClientProvider);
      return BackendLearningRepository(apiClient: client);
    });

/// Provider exposing the active [LearningRepository] implementation.
///
/// SELECTION POLICY:
/// - Offline demo mode enabled (`isDemoModeProvider == true`): returns [MockLearningRepository].
/// - Authenticated / Live environment (Firebase initialized): returns [FirestoreLearningRepository]
///   for direct, low-latency, scalable reading of the public 1,415 question catalogue from Cloud Firestore.
/// - Uninitialized test environment: returns [MockLearningRepository].
///
/// NOTE ON BACKEND PRESERVATION:
/// [BackendLearningRepository] is preserved for secure server-side answer verification and exam scoring.
final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  final isDemoMode = ref.watch(isDemoModeProvider);
  if (isDemoMode) {
    return ref.watch(mockLearningRepositoryProvider);
  }

  try {
    if (Firebase.apps.isNotEmpty) {
      return ref.watch(firestoreLearningRepositoryProvider);
    }
  } catch (_) {
    // Firebase uninitialized in test runner environment
  }

  return ref.watch(mockLearningRepositoryProvider);
});

/// Provider exposing the repository responsible for secure server-side answer verification.
///
/// SELECTION POLICY:
/// - In live / authenticated environments (Firebase initialized and not in offline demo mode):
///   routes answer verification exclusively to [BackendLearningRepository], which evaluates
///   correctness authoritatively against the Node.js Express backend (`POST /api/questions/:id/check`).
/// - Public question catalogue reading remains handled by [FirestoreLearningRepository].
/// - In demo mode or uninitialized test environments: falls back to [MockLearningRepository].
final answerCheckingRepositoryProvider = Provider<LearningRepository>((ref) {
  final isDemoMode = ref.watch(isDemoModeProvider);
  if (isDemoMode) {
    return ref.watch(mockLearningRepositoryProvider);
  }

  try {
    if (Firebase.apps.isNotEmpty) {
      return ref.watch(backendLearningRepositoryProvider);
    }
  } catch (_) {
    // Firebase uninitialized in test runner environment
  }

  return ref.watch(mockLearningRepositoryProvider);
});

/// FutureProvider querying all supported driving license classes.
final drivingClassesProvider = FutureProvider<List<DrivingClass>>((ref) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getDrivingClasses();
});

/// Provider for tracking currently selected driving class in the learning module (defaults to 'GW').
final selectedLearningClassProvider =
    NotifierProvider<SelectedLearningClassNotifier, String>(() {
      return SelectedLearningClassNotifier();
    });

class SelectedLearningClassNotifier extends Notifier<String> {
  @override
  String build() => 'GW';

  void selectClass(String code) {
    state = code;
  }
}

/// FutureProvider querying learning units, optionally filtered by driving class code (e.g. "GW").
///
/// In live Firestore / Backend mode, enriches each topic unit with the student's real-time
/// Leitner box progress and readiness metrics from [studentProgressMapProvider] and
/// [practiceActivityMapProvider].
final learningUnitsProvider =
    FutureProvider.family<List<LearningUnit>, String?>((ref, classCode) async {
      final repo = ref.watch(learningRepositoryProvider);
      final units = await repo.getLearningUnits(drivingClassId: classCode);

      if (repo is! FirestoreLearningRepository &&
          repo is! BackendLearningRepository) {
        return units;
      }

      final questions = await repo.getQuestions(drivingClassId: classCode);
      if (questions.isEmpty) {
        return units;
      }

      final progressMap =
          ref.watch(studentProgressMapProvider).value ?? const {};
      final practiceOutcomes =
          ref.watch(practiceActivityMapProvider).value ?? const {};

      final questionsByTopicId = <int, List<Question>>{};
      final questionsByTitleKey = <String, List<Question>>{};

      for (final q in questions) {
        final effectiveTopicId =
            q.topicId ??
            TopicLocalizationResolver.inferTopicId(
              subTopic: q.subTopic,
              topic: q.topic,
            );
        if (effectiveTopicId != null) {
          questionsByTopicId
              .putIfAbsent(effectiveTopicId, () => [])
              .add(q);
        }
        final key =
            (q.subTopic?.trim().isNotEmpty == true
                    ? q.subTopic!
                    : (q.topic ?? 'general'))
                .trim()
                .toLowerCase();
        questionsByTitleKey.putIfAbsent(key, () => []).add(q);
      }

      return units.map((unit) {
        final unitTopicId =
            unit.topicId ??
            TopicLocalizationResolver.extractTopicIdFromUnitId(unit.id);
        final unitQuestions = unitTopicId != null &&
                questionsByTopicId.containsKey(unitTopicId)
            ? questionsByTopicId[unitTopicId]!
            : (questionsByTitleKey[unit.title.trim().toLowerCase()] ??
                  const <Question>[]);

        if (unitQuestions.isEmpty) {
          return unit;
        }

        int box0 = 0;
        int box1 = 0;
        int box2 = 0;
        int box3 = 0;

        for (final q in unitQuestions) {
          final prog = progressMap[q.id];
          final outcome = practiceOutcomes[q.id];
          if (prog?.studyStatus == StudyStatus.reviewed) {
            box3++;
          } else if (outcome?.isCorrect == true) {
            box2++;
          } else if (prog != null || outcome != null) {
            box1++;
          } else {
            box0++;
          }
        }

        final total = unitQuestions.length;
        final readiness = total > 0 ? (box3 / total) * 100.0 : 0.0;
        final String phaseLabel;
        final String phaseIcon;
        if (readiness >= 100.0 && total > 0) {
          phaseLabel = 'Exam-ready';
          phaseIcon = '✅';
        } else if (readiness >= 60.0) {
          phaseLabel = 'Nearly ready';
          phaseIcon = '🎯';
        } else if (box1 + box2 + box3 > 0) {
          phaseLabel = 'In progress';
          phaseIcon = '📈';
        } else {
          phaseLabel = 'Start-up phase';
          phaseIcon = '🚦';
        }

        return unit.copyWith(
          topicId: unitTopicId ?? unit.topicId,
          totalQuestions: total,
          examReadyCount: box3,
          box0Count: box0,
          box1Count: box1,
          box2Count: box2,
          box3Count: box3,
          readinessPercentage: readiness,
          phaseLabel: phaseLabel,
          phaseIcon: phaseIcon,
        );
      }).toList(growable: false);
    });

/// FutureProvider querying all questions for a specific driving class code (e.g. "GW" -> 42 questions, "B" -> 32 questions).
final classQuestionsProvider = FutureProvider.family<List<Question>, String>((
  ref,
  classCode,
) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getQuestions(drivingClassId: classCode);
});

/// FutureProvider looking up a single question by its public question number (e.g. 1278).
final questionLookupProvider = FutureProvider.family<Question?, int>((
  ref,
  questionNumber,
) async {
  final repo = ref.watch(learningRepositoryProvider);
  final currentClass = ref.watch(selectedLearningClassProvider);
  return repo.getQuestionByNumber(questionNumber, drivingClassId: currentClass);
});

/// FutureProvider looking up an individual question by its canonical document ID (e.g. "AT_GW_021").
final questionByIdProvider = FutureProvider.family<Question?, String>((
  ref,
  questionId,
) async {
  final repo = ref.watch(learningRepositoryProvider);
  return repo.getQuestionById(questionId);
});

/// FutureProvider querying all active questions for a specific topic within a driving class.
final topicQuestionsProvider =
    FutureProvider.family<List<Question>, ({String classCode, int topicId})>((
      ref,
      params,
    ) async {
      final repo = ref.watch(learningRepositoryProvider);
      if (repo is FirestoreLearningRepository) {
        return repo.getQuestionsByTopic(
          params.topicId,
          drivingClassId: params.classCode,
        );
      }
      final allQuestions = await repo.getQuestions(
        drivingClassId: params.classCode,
      );
      return allQuestions
          .where((q) => q.topicId == params.topicId)
          .toList(growable: false);
    });

/// FutureProvider querying a paginated slice of questions from the active repository.
final paginatedQuestionsProvider =
    FutureProvider.family<List<Question>, ({String classCode, int? topicId, int limit})>((
      ref,
      params,
    ) async {
      final repo = ref.watch(learningRepositoryProvider);
      if (repo is FirestoreLearningRepository) {
        return repo.getQuestionsPaginated(
          drivingClassId: params.classCode,
          topicId: params.topicId,
          limit: params.limit,
        );
      }
      final questions = await repo.getQuestions(
        drivingClassId: params.classCode,
      );
      return questions.take(params.limit).toList();
    });

/// Provider for language display preference in question cards and detail view ('bilingual', 'en', 'de').
final questionLanguageModeProvider =
    NotifierProvider<QuestionLanguageModeNotifier, String>(() {
      return QuestionLanguageModeNotifier();
    });

class QuestionLanguageModeNotifier extends Notifier<String> {
  @override
  String build() => 'bilingual';

  void setMode(String mode) {
    state = mode;
  }

  void toggleLanguage() {
    if (state == 'bilingual') {
      state = 'en';
    } else if (state == 'en') {
      state = 'de';
    } else {
      state = 'bilingual';
    }
  }
}

/// Interactive study selection notifier managing option selections for questions.
///
/// Stores `Map<String, Set<String>>` (questionId -> Set of selected option IDs).
/// Automatically synchronizes with [studentProgressMapProvider] and persists
/// selection modifications to [learningProgressRepositoryProvider].
class QuestionStudySelectionNotifier
    extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() {
    final progressMapAsync = ref.watch(studentProgressMapProvider);
    final map = <String, Set<String>>{};
    if (progressMapAsync.hasValue && progressMapAsync.value != null) {
      for (final entry in progressMapAsync.value!.entries) {
        if (entry.value.selectedOptionIds.isNotEmpty) {
          map[entry.key] = Set<String>.from(entry.value.selectedOptionIds);
        }
      }
    }
    return map;
  }

  void toggleOption(
    String questionId,
    String optionId,
    QuestionSelectionMode mode, {
    String moduleCode = 'GW',
    String? topic,
    int? questionNumber,
  }) {
    final updated = Map<String, Set<String>>.from(
      state.map((k, v) => MapEntry(k, Set<String>.from(v))),
    );
    final current = updated[questionId] ?? <String>{};

    if (mode == QuestionSelectionMode.multiple) {
      if (current.contains(optionId)) {
        current.remove(optionId);
      } else {
        current.add(optionId);
      }
      if (current.isEmpty) {
        updated.remove(questionId);
      } else {
        updated[questionId] = current;
      }
    } else if (mode == QuestionSelectionMode.single) {
      if (current.contains(optionId)) {
        updated.remove(questionId);
      } else {
        updated[questionId] = {optionId};
      }
    }

    state = updated;

    // Asynchronously persist to the active progress repository
    final repo = ref.read(learningProgressRepositoryProvider);
    final selectedList = updated[questionId]?.toList() ?? const <String>[];
    repo.saveSelectedOptions(
      questionId: questionId,
      moduleCode: moduleCode,
      optionIds: selectedList,
      topic: topic,
      questionNumber: questionNumber,
    );
  }

  void clearQuestion(
    String questionId, {
    String moduleCode = 'GW',
    String? topic,
    int? questionNumber,
  }) {
    final updated = Map<String, Set<String>>.from(state);
    updated.remove(questionId);
    state = updated;

    // Asynchronously reset selections in the progress repository
    final repo = ref.read(learningProgressRepositoryProvider);
    repo.resetQuestionSelection(
      questionId: questionId,
      moduleCode: moduleCode,
      topic: topic,
      questionNumber: questionNumber,
    );
  }
}

final questionStudySelectionProvider =
    NotifierProvider<QuestionStudySelectionNotifier, Map<String, Set<String>>>(
      () {
        return QuestionStudySelectionNotifier();
      },
    );

/// Family provider returning the selected option IDs for a specific question.
final questionSelectedOptionsProvider = Provider.family<Set<String>, String>((
  ref,
  questionId,
) {
  final all = ref.watch(questionStudySelectionProvider);
  return all[questionId] ?? const <String>{};
});

/// Notifier managing asynchronous answer checking results across questions in Learn mode.
class QuestionCheckResultsNotifier
    extends Notifier<Map<String, AsyncValue<QuestionCheckResult?>>> {
  @override
  Map<String, AsyncValue<QuestionCheckResult?>> build() => {};

  Future<void> checkAnswer({
    required String questionId,
    required List<String> selectedOptionIds,
    String moduleCode = 'GW',
    String? topic,
    int? questionNumber,
  }) async {
    state = {
      ...state,
      questionId: const AsyncValue.loading(),
    };
    try {
      final repo = ref.read(answerCheckingRepositoryProvider);
      final result = await repo.checkQuestionAnswer(
        questionId: questionId,
        selectedOptionIds: selectedOptionIds,
      );
      state = {
        ...state,
        questionId: AsyncValue.data(result),
      };

      // Persist both correct and incorrect verified outcomes locally per UID
      await ref
          .read(practiceActivityMapProvider.notifier)
          .recordCheck(
            questionId: questionId,
            moduleCode: moduleCode,
            isCorrect: result.isCorrect,
            topic: topic,
            questionNumber: questionNumber,
          );

      final progressRepo = ref.read(learningProgressRepositoryProvider);
      if (result.isCorrect) {
        await progressRepo.markQuestionReviewed(
          questionId: questionId,
          moduleCode: moduleCode,
          reviewed: true,
          topic: topic,
          questionNumber: questionNumber,
        );
      } else if (selectedOptionIds.isNotEmpty) {
        await progressRepo.saveSelectedOptions(
          questionId: questionId,
          moduleCode: moduleCode,
          optionIds: selectedOptionIds,
          topic: topic,
          questionNumber: questionNumber,
        );
      }
    } catch (e, st) {
      state = {
        ...state,
        questionId: AsyncValue.error(e, st),
      };
    }
  }

  void reset(String questionId) {
    if (!state.containsKey(questionId)) return;
    final copy = Map<String, AsyncValue<QuestionCheckResult?>>.from(state);
    copy.remove(questionId);
    state = copy;
  }
}

final questionCheckResultsProvider = NotifierProvider<
  QuestionCheckResultsNotifier,
  Map<String, AsyncValue<QuestionCheckResult?>>
>(() {
  return QuestionCheckResultsNotifier();
});

/// Family provider exposing the verification result for a specific question.
final questionCheckProvider =
    Provider.family<AsyncValue<QuestionCheckResult?>, String>((
      ref,
      questionId,
    ) {
      final all = ref.watch(questionCheckResultsProvider);
      return all[questionId] ?? const AsyncValue.data(null);
    });

