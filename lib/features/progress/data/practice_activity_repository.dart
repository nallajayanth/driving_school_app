import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../exam_history/domain/exam_attempt.dart';

/// Verified answer outcome for a question practiced in Learning mode.
class PracticeQuestionOutcome {
  const PracticeQuestionOutcome({
    required this.questionId,
    required this.moduleCode,
    required this.isCorrect,
    required this.checkedAt,
    this.topic,
    this.questionNumber,
    this.attemptsCount = 1,
  });

  final String questionId;
  final String moduleCode;
  final bool isCorrect;
  final DateTime checkedAt;
  final String? topic;
  final int? questionNumber;
  final int attemptsCount;

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'moduleCode': moduleCode,
      'isCorrect': isCorrect,
      'checkedAt': checkedAt.toIso8601String(),
      if (topic != null) 'topic': topic,
      if (questionNumber != null) 'questionNumber': questionNumber,
      'attemptsCount': attemptsCount,
    };
  }

  factory PracticeQuestionOutcome.fromJson(Map<String, dynamic> json) {
    return PracticeQuestionOutcome(
      questionId: (json['questionId'] as String?) ?? '',
      moduleCode: (json['moduleCode'] as String?) ?? 'GW',
      isCorrect: (json['isCorrect'] as bool?) ?? false,
      checkedAt: DateTime.tryParse((json['checkedAt'] as String?) ?? '') ??
          DateTime.now(),
      topic: json['topic'] as String?,
      questionNumber: (json['questionNumber'] as num?)?.toInt(),
      attemptsCount: (json['attemptsCount'] as num?)?.toInt() ?? 1,
    );
  }
}

/// Persists user-scoped verified practice check outcomes and offline exam history
/// cache in [SharedPreferences].
///
/// Strictly isolated per Firebase UID so logging out or switching accounts
/// never leaks or mixes another learner's activity or exam history.
class PracticeActivityRepository {
  PracticeActivityRepository({Future<SharedPreferences> Function()? prefsFactory})
      : _prefsFactory = prefsFactory ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefsFactory;

  static const String _practicePrefix = 'powerdrive_practice_checks_';
  static const String _examCachePrefix = 'powerdrive_cached_exams_';

  String _practiceKey(String uid) => '$_practicePrefix$uid';
  String _examCacheKey(String uid) => '$_examCachePrefix$uid';

  /// Loads all saved verified practice check outcomes for [uid].
  Future<Map<String, PracticeQuestionOutcome>> getPracticeOutcomes(
    String uid,
  ) async {
    if (uid.trim().isEmpty) return const {};
    try {
      final prefs = await _prefsFactory();
      final raw = prefs.getString(_practiceKey(uid));
      if (raw == null || raw.isEmpty) return const {};

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, PracticeQuestionOutcome>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          final outcome = PracticeQuestionOutcome.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          if (outcome.questionId.isNotEmpty) {
            result[entry.key] = outcome;
          }
        }
      }
      return result;
    } catch (e) {
      debugPrint(
        '[PracticeActivityRepository] Failed to read practice outcomes for $uid: $e',
      );
      return const {};
    }
  }

  /// Records a verified practice answer check outcome for [uid] and returns
  /// the updated outcome map.
  Future<Map<String, PracticeQuestionOutcome>> recordPracticeCheck({
    required String uid,
    required String questionId,
    required String moduleCode,
    required bool isCorrect,
    String? topic,
    int? questionNumber,
    DateTime? checkedAt,
  }) async {
    if (uid.trim().isEmpty || questionId.trim().isEmpty) {
      return const {};
    }
    final existing = Map<String, PracticeQuestionOutcome>.from(
      await getPracticeOutcomes(uid),
    );
    final prev = existing[questionId];
    existing[questionId] = PracticeQuestionOutcome(
      questionId: questionId,
      moduleCode: moduleCode.toUpperCase(),
      isCorrect: isCorrect,
      checkedAt: checkedAt ?? DateTime.now(),
      topic: topic ?? prev?.topic,
      questionNumber: questionNumber ?? prev?.questionNumber,
      attemptsCount: (prev?.attemptsCount ?? 0) + 1,
    );

    try {
      final prefs = await _prefsFactory();
      final payload = {
        for (final entry in existing.entries) entry.key: entry.value.toJson(),
      };
      await prefs.setString(_practiceKey(uid), jsonEncode(payload));
    } catch (e) {
      debugPrint(
        '[PracticeActivityRepository] Failed to persist practice check: $e',
      );
    }

    return existing;
  }

  /// Caches fetched backend exam attempts for [uid] for offline resilience.
  Future<void> cacheExamHistory(String uid, List<ExamAttempt> attempts) async {
    if (uid.trim().isEmpty) return;
    try {
      final prefs = await _prefsFactory();
      final payload = attempts.map((a) => a.toJson()).toList();
      await prefs.setString(_examCacheKey(uid), jsonEncode(payload));
    } catch (e) {
      debugPrint(
        '[PracticeActivityRepository] Failed to cache exam history for $uid: $e',
      );
    }
  }

  /// Appends/prepends a newly submitted [attempt] into [uid]'s offline exam cache.
  Future<void> upsertCachedExamAttempt(String uid, ExamAttempt attempt) async {
    if (uid.trim().isEmpty) return;
    final current = await getCachedExamHistory(uid);
    final deduped = [
      attempt,
      ...current.where((item) => item.id != attempt.id),
    ];
    await cacheExamHistory(uid, deduped);
  }

  /// Loads locally cached exam attempts for [uid].
  Future<List<ExamAttempt>> getCachedExamHistory(String uid) async {
    if (uid.trim().isEmpty) return const [];
    try {
      final prefs = await _prefsFactory();
      final raw = prefs.getString(_examCacheKey(uid));
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((e) => ExamAttempt.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      debugPrint(
        '[PracticeActivityRepository] Failed to load cached exam history: $e',
      );
      return const [];
    }
  }

  /// Clears locally persisted practice checks and cached exams for [uid].
  Future<void> clearUserLocalActivity(String uid) async {
    if (uid.trim().isEmpty) return;
    try {
      final prefs = await _prefsFactory();
      await prefs.remove(_practiceKey(uid));
      await prefs.remove(_examCacheKey(uid));
    } catch (e) {
      debugPrint(
        '[PracticeActivityRepository] Failed to clear user activity for $uid: $e',
      );
    }
  }
}
