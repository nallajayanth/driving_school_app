import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import '../domain/driving_class.dart';
import '../domain/learning_unit.dart';
import '../domain/question.dart';
import '../domain/question_check_result.dart';
import '../domain/topic_localization_resolver.dart';
import 'firestore_query_strategy.dart';
import 'learning_repository.dart';
import 'question_mapper.dart';

/// Firebase Cloud Firestore implementation of [LearningRepository].
///
/// Communicates with the live Austrian driving theory question bank in
/// Cloud Firestore (`questions` collection).
///
/// CRITICAL SECURITY ENFORCEMENT:
/// Queries only the public `questions` collection. The private
/// `answer_keys` collection is never accessed or queried by the client.
class FirestoreLearningRepository implements LearningRepository {
  FirestoreLearningRepository({firestore.FirebaseFirestore? firestoreInstance})
    : _firestore = firestoreInstance ?? firestore.FirebaseFirestore.instance;

  final firestore.FirebaseFirestore _firestore;

  /// In-memory cache by module code (e.g. "GW", "B") to prevent redundant
  /// network requests while navigating within the app.
  final Map<String, List<Question>> _cachedQuestionsByClass = {};

  /// In-memory individual question cache by document ID.
  final Map<String, Question> _cachedQuestionsById = {};

  @override
  Future<List<DrivingClass>> getDrivingClasses() async {
    // Austrian license classes supported in the canonical catalog
    return const [
      DrivingClass(
        id: 'class_gw',
        code: 'GW',
        name: 'GW',
        preliminaryExamQuestionsCount: 40,
        description: 'Grundwissen (General Knowledge - 1,041 Questions)',
      ),
      DrivingClass(
        id: 'class_b',
        code: 'B',
        name: 'B',
        preliminaryExamQuestionsCount: 40,
        description: 'Klasse B (Passenger Car - 374 Questions)',
      ),
    ];
  }

  @override
  Future<List<Question>> getQuestions({
    String? drivingClassId,
    bool forceRefresh = false,
  }) async {
    final targetModule = FirestoreQueryStrategy.resolveModuleCodeForClass(
      drivingClassId ?? 'GW',
    );

    if (!forceRefresh && _cachedQuestionsByClass.containsKey(targetModule)) {
      return List.unmodifiable(_cachedQuestionsByClass[targetModule]!);
    }

    String projectId = 'unknown';
    try {
      projectId = _firestore.app.options.projectId;
    } catch (_) {}

    String authUserId = 'none';
    try {
      final user = firebase_auth.FirebaseAuth.instance.currentUser;
      if (user != null) {
        authUserId =
            'UID(${user.uid.length >= 6 ? user.uid.substring(0, 6) : user.uid}...)';
      }
    } catch (_) {}

    debugPrint(
      '[FirestoreLearningRepository] Project: $projectId | User: $authUserId | '
      'Querying module $targetModule (active: true, client-side sort)',
    );

    // Query active questions for the target module without composite index dependency
    final snapshot = await _firestore
        .collection(FirestoreQueryStrategy.questionsCollection)
        .where('moduleCode', isEqualTo: targetModule)
        .where('isActive', isEqualTo: true)
        .get();

    final questions =
        snapshot.docs
            .map((doc) => QuestionMapper.fromFirestore(doc.data(), doc.id))
            .toList(growable: true);

    // Deterministic client-side sorting by question number
    questions.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));

    debugPrint(
      '[FirestoreLearningRepository] Project: $projectId | '
      'Successfully retrieved ${questions.length} documents for module $targetModule',
    );

    _cachedQuestionsByClass[targetModule] = questions;

    for (final q in questions) {
      _cachedQuestionsById[q.id] = q;
    }

    return List.unmodifiable(questions);
  }

  /// Paginated query fetching a slice of questions.
  Future<List<Question>> getQuestionsPaginated({
    String? drivingClassId,
    int? topicId,
    int limit = 50,
    firestore.DocumentSnapshot? startAfterDocument,
  }) async {
    final allQuestions = await getQuestions(drivingClassId: drivingClassId);
    var filtered = allQuestions;
    if (topicId != null) {
      filtered = filtered.where((q) => q.topicId == topicId).toList();
    }
    return filtered.take(limit).toList();
  }

  /// Fetches all active questions for a specific topic within a driving class.
  Future<List<Question>> getQuestionsByTopic(
    int topicId, {
    String? drivingClassId,
  }) async {
    final allQuestions = await getQuestions(drivingClassId: drivingClassId);
    return allQuestions
        .where((q) => q.topicId == topicId)
        .toList(growable: false);
  }

  @override
  Future<Question?> getQuestionById(String id) async {
    if (_cachedQuestionsById.containsKey(id)) {
      return _cachedQuestionsById[id];
    }

    final doc = await _firestore
        .collection(FirestoreQueryStrategy.questionsCollection)
        .doc(id)
        .get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    final question = QuestionMapper.fromFirestore(doc.data()!, doc.id);
    _cachedQuestionsById[question.id] = question;
    return question;
  }

  @override
  Future<Question?> getQuestionByNumber(
    int questionNumber, {
    String? drivingClassId,
  }) async {
    // 1. Check in-memory cache first
    if (drivingClassId != null &&
        _cachedQuestionsByClass.containsKey(drivingClassId)) {
      final match = _cachedQuestionsByClass[drivingClassId]!
          .where((q) => q.questionNumber == questionNumber)
          .firstOrNull;
      if (match != null) return match;
    }

    for (final cachedList in _cachedQuestionsByClass.values) {
      for (final q in cachedList) {
        if (q.questionNumber == questionNumber) {
          if (drivingClassId == null ||
              q.drivingClassId.toUpperCase() == drivingClassId.toUpperCase()) {
            return q;
          }
        }
      }
    }

    // 2. Direct document lookups using standard Austrian document ID formats
    // e.g. AT_GW_021, AT_GW_464, AT_B_001
    final numPadded = questionNumber.toString().padLeft(3, '0');
    final rawNum = questionNumber.toString();

    final candidateIds = <String>[];
    if (drivingClassId != null) {
      final mod = drivingClassId.toUpperCase();
      candidateIds.add('AT_${mod}_$numPadded');
      candidateIds.add('AT_${mod}_$rawNum');
    }
    candidateIds.addAll([
      'AT_GW_$numPadded',
      'AT_GW_$rawNum',
      'AT_B_$numPadded',
      'AT_B_$rawNum',
    ]);

    for (final id in candidateIds) {
      final doc = await getQuestionById(id);
      if (doc != null && doc.questionNumber == questionNumber) {
        return doc;
      }
    }

    // 3. Fallback: Query by questionNumber field directly
    final targetModule = drivingClassId != null
        ? FirestoreQueryStrategy.resolveModuleCodeForClass(drivingClassId)
        : null;

    firestore.Query<Map<String, dynamic>> query = _firestore
        .collection(FirestoreQueryStrategy.questionsCollection)
        .where('questionNumber', isEqualTo: questionNumber)
        .where('isActive', isEqualTo: true);

    if (targetModule != null) {
      query = query.where('moduleCode', isEqualTo: targetModule);
    }

    final querySnap = await query.limit(1).get();
    if (querySnap.docs.isNotEmpty) {
      final doc = querySnap.docs.first;
      final question = QuestionMapper.fromFirestore(doc.data(), doc.id);
      _cachedQuestionsById[question.id] = question;
      return question;
    }

    return null;
  }

  @override
  Future<List<LearningUnit>> getLearningUnits({String? drivingClassId}) async {
    final targetClass = drivingClassId ?? 'GW';
    final questions = await getQuestions(drivingClassId: targetClass);

    if (questions.isEmpty) {
      return const [];
    }

    // Group questions cleanly by topicId (with subTopic fallback when topicId is null)
    final Map<int, List<Question>> topicGroups = {};
    final Map<int, String> topicCategories = {};
    final Map<int, String> topicSubTitles = {};

    for (final q in questions) {
      final tId =
          q.topicId ??
          TopicLocalizationResolver.inferTopicId(
            subTopic: q.subTopic,
            topic: q.topic,
          ) ??
          0;
      topicGroups.putIfAbsent(tId, () => []).add(q);
      final rawTopic = q.topic?.trim();
      if (rawTopic != null && rawTopic.isNotEmpty) {
        topicCategories.putIfAbsent(tId, () => rawTopic);
      }
      final rawSubTopic = q.subTopic?.trim();
      if (rawSubTopic != null && rawSubTopic.isNotEmpty) {
        topicSubTitles.putIfAbsent(tId, () => rawSubTopic);
      }
    }

    final sortedTopicIds = topicGroups.keys.toList()..sort();
    final List<LearningUnit> units = [];

    for (final tId in sortedTopicIds) {
      final topicQuestions = topicGroups[tId]!;
      final meta = TopicLocalizationResolver.topicsById[tId];
      final categoryName =
          topicCategories[tId] ?? meta?.categoryDe ?? 'Topic $tId';
      final unitTitle =
          topicSubTitles[tId] ??
          meta?.subTopicDe ??
          topicCategories[tId] ??
          'Topic $tId';

      units.add(
        LearningUnit(
          id: 'unit_${targetClass.toLowerCase()}_$tId',
          topicId: tId > 0 ? tId : null,
          drivingClassId: targetClass,
          categoryName: categoryName,
          title: unitTitle,
          totalQuestions: topicQuestions.length,
          examReadyCount: 0,
          box0Count: topicQuestions.length,
          box1Count: 0,
          box2Count: 0,
          box3Count: 0,
          readinessPercentage: 0.0,
          phaseLabel: 'Start-up phase',
          phaseIcon: '🚦',
        ),
      );
    }

    return List.unmodifiable(units);
  }

  @override
  Future<List<LearningUnit>> searchLearningUnits(String query) async {
    final trimmed = query.trim().toLowerCase();
    final allGwUnits = await getLearningUnits(drivingClassId: 'GW');
    final allBUnits = await getLearningUnits(drivingClassId: 'B');
    final combined = [...allGwUnits, ...allBUnits];

    if (trimmed.isEmpty) return combined;

    return combined
        .where(
          (u) =>
              u.title.toLowerCase().contains(trimmed) ||
              u.categoryName.toLowerCase().contains(trimmed),
        )
        .toList();
  }

  @override
  Future<QuestionCheckResult> checkQuestionAnswer({
    required String questionId,
    required List<String> selectedOptionIds,
  }) async {
    // In production, answer keys are protected on the backend API.
    // Client-side Firestore direct access does not expose answer keys.
    throw UnsupportedError(
      'Evaluating answer correctness requires backend API verification via BackendLearningRepository.',
    );
  }

  /// Clears in-memory caches.
  void clearCache() {
    _cachedQuestionsByClass.clear();
    _cachedQuestionsById.clear();
  }
}
