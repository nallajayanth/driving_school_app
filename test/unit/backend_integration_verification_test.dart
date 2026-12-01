import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:driving_school_mobile_app/core/config/api_config.dart';
import 'package:driving_school_mobile_app/core/network/api_client.dart';
import 'package:driving_school_mobile_app/core/network/api_exception.dart';
import 'package:driving_school_mobile_app/features/exam_history/data/backend_exam_repository.dart';
import 'package:driving_school_mobile_app/features/exam_history/domain/exam_attempt.dart';
import 'package:driving_school_mobile_app/features/learning/data/backend_learning_repository.dart';
import 'package:driving_school_mobile_app/features/learning/data/firestore_learning_repository.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_providers.dart';

class _FakeFirestore extends Fake implements FirebaseFirestore {}

void main() {
  group('Backend Integration & Answer Submission Verification Suite (13 Tests)', () {
    late String originalBaseUrl;

    setUp(() {
      originalBaseUrl = ApiConfig.baseUrl;
      ApiConfig.setBaseUrl('https://driving-school-app-backend.vercel.app');
    });

    tearDown(() {
      ApiConfig.setBaseUrl(originalBaseUrl);
    });

    // 1. QuestionCheckNotifier uses BackendLearningRepository
    test('1. QuestionCheckNotifier uses BackendLearningRepository for verification', () async {
      bool backendCalled = false;
      final mockHttpClient = MockClient((request) async {
        if (request.url.path.contains('/api/questions/AT_GW_464/check')) {
          backendCalled = true;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'questionId': 'AT_GW_464',
                'isCorrect': true,
                'correctOptionIds': ['D'],
                'explanation': 'Test explanation',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      final customApiClient = ApiClient(
        httpClient: mockHttpClient,
        tokenProvider: ({forceRefresh = false}) async => 'mock_token',
      );

      final container = ProviderContainer(
        overrides: [
          backendLearningRepositoryProvider.overrideWithValue(
            BackendLearningRepository(apiClient: customApiClient),
          ),
          answerCheckingRepositoryProvider.overrideWith((ref) {
            return ref.watch(backendLearningRepositoryProvider);
          }),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(questionCheckResultsProvider.notifier)
          .checkAnswer(questionId: 'AT_GW_464', selectedOptionIds: ['D']);

      expect(backendCalled, isTrue);
      final checkState = container.read(questionCheckProvider('AT_GW_464'));
      expect(checkState.asData?.value?.isCorrect, isTrue);
    });

    // 2. FirestoreLearningRepository is NOT used for answer verification
    test('2. FirestoreLearningRepository deliberately throws UnsupportedError on answer checking', () async {
      final firestoreRepo = FirestoreLearningRepository(firestoreInstance: _FakeFirestore());
      expect(
        () => firestoreRepo.checkQuestionAnswer(
          questionId: 'AT_GW_464',
          selectedOptionIds: ['D'],
        ),
        throwsA(isA<UnsupportedError>()),
      );
    });

    // 3. Firebase ID token is attached to outgoing requests
    test('3. ApiClient attaches Firebase ID token as Bearer header', () async {
      String? capturedAuthHeader;
      final mockHttpClient = MockClient((request) async {
        capturedAuthHeader = request.headers['Authorization'];
        return http.Response(
          jsonEncode({'success': true, 'data': {'isCorrect': true}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(
        httpClient: mockHttpClient,
        tokenProvider: ({forceRefresh = false}) async => 'real_genuine_firebase_id_token_xyz',
      );

      final repo = BackendLearningRepository(apiClient: apiClient);
      await repo.checkQuestionAnswer(questionId: 'AT_GW_464', selectedOptionIds: ['D']);

      expect(capturedAuthHeader, equals('Bearer real_genuine_firebase_id_token_xyz'));
    });

    // 4. Correct practice answer
    test('4. Correct practice answer returns isCorrect: true', () async {
      final mockHttpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'questionId': 'AT_GW_464',
              'isCorrect': true,
              'correctOptionIds': ['D'],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );
      final result = await repo.checkQuestionAnswer(
        questionId: 'AT_GW_464',
        selectedOptionIds: ['D'],
      );

      expect(result.isCorrect, isTrue);
      expect(result.questionId, equals('AT_GW_464'));
    });

    // 5. Incorrect practice answer
    test('5. Incorrect practice answer returns isCorrect: false', () async {
      final mockHttpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'questionId': 'AT_GW_464',
              'isCorrect': false,
              'correctOptionIds': ['D'],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );
      final result = await repo.checkQuestionAnswer(
        questionId: 'AT_GW_464',
        selectedOptionIds: ['A'],
      );

      expect(result.isCorrect, isFalse);
    });

    // 6. Multi-select exact matching
    test('6. Multi-select exact matching evaluates accurately', () async {
      final mockHttpClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final selected = (body['selectedOptionIds'] as List<dynamic>).cast<String>();
        final isExact = selected.length == 2 && selected.contains('A') && selected.contains('B');

        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'questionId': 'AT_B_1034',
              'isCorrect': isExact,
              'correctOptionIds': ['A', 'B'],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );

      final exactResult = await repo.checkQuestionAnswer(
        questionId: 'AT_B_1034',
        selectedOptionIds: ['A', 'B'],
      );
      expect(exactResult.isCorrect, isTrue);

      final partialResult = await repo.checkQuestionAnswer(
        questionId: 'AT_B_1034',
        selectedOptionIds: ['A'],
      );
      expect(partialResult.isCorrect, isFalse);
    });

    // 7. 401 authentication error handling
    test('7. 401 authentication error throws ApiException with isUnauthorized: true', () async {
      final mockHttpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized', 'message': 'Invalid token'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );

      expect(
        () => repo.checkQuestionAnswer(
          questionId: 'AT_GW_464',
          selectedOptionIds: ['D'],
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isUnauthorized, 'isUnauthorized', isTrue),
        ),
      );
    });

    // 8. 404 unresolved answer key handling
    test('8. 404 unresolved answer key throws ApiException with isNotFound: true', () async {
      final mockHttpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Not Found',
            'message': "Question with ID 'AT_GW_1322' not found or answer key unavailable",
          }),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );

      expect(
        () => repo.checkQuestionAnswer(
          questionId: 'AT_GW_1322',
          selectedOptionIds: ['A'],
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isNotFound, 'isNotFound', isTrue)
              .having((e) => e.message, 'message', contains('answer key unavailable')),
        ),
      );
    });

    // 9. Network failure handling
    test('9. Network failure throws ApiException with isNetworkError: true', () async {
      final mockHttpClient = MockClient((request) async {
        throw const SocketException('Connection refused');
      });

      final repo = BackendLearningRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
      );

      expect(
        () => repo.checkQuestionAnswer(
          questionId: 'AT_GW_464',
          selectedOptionIds: ['D'],
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'isNetworkError', isTrue),
        ),
      );
    });

    // 10. Practice exam submission
    test('10. Practice exam submission calculates results authoritatively on server', () async {
      final mockHttpClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['moduleCode'], equals('GW'));
        expect(body['examMode'], equals('practice'));
        expect(body.containsKey('submissionId'), isTrue);

        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 'attempt_123',
              'moduleCode': 'GW',
              'examMode': 'practice',
              'totalQuestions': 40,
              'awardedPoints': 38,
              'percentage': 95.0,
              'passed': true,
              'hasUnresolvedQuestions': false,
              'requiresReview': false,
              'statusLabel': 'Bestanden',
            },
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendExamRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
        learningRepository: BackendLearningRepository(
          apiClient: ApiClient(httpClient: mockHttpClient),
        ),
      );

      final attempt = await repo.submitExamAnswers(
        moduleCode: 'GW',
        answers: {
          'AT_GW_464': {'D'},
        },
      );

      expect(attempt.isPassed, isTrue);
      expect(attempt.scorePercentage, equals(95.0));
      expect(attempt.pointsScored, equals(38));
      expect(attempt.requiresReview, isFalse);
    });

    // 11. Official exam HTTP 422 response
    test('11. Official exam with unconfigured points throws 422 and surfaces clear message', () async {
      final mockHttpClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': 'Unprocessable Entity',
            'message': 'Official exam mode cannot be processed: official scoring and point allocation metadata is not yet configured for official certification. Please submit in practice mode.',
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = BackendExamRepository(
        apiClient: ApiClient(httpClient: mockHttpClient),
        learningRepository: BackendLearningRepository(
          apiClient: ApiClient(httpClient: mockHttpClient),
        ),
      );

      expect(
        () => repo.submitExamAnswers(
          moduleCode: 'GW',
          answers: {'AT_GW_464': {'D'}},
          examMode: 'official',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isUnprocessable, 'isUnprocessable', isTrue)
              .having((e) => e.message, 'message', contains('Please submit in practice mode')),
        ),
      );
    });

    // 12. No answer-key leakage in ExamAttempt
    test('12. ExamAttempt domain model does not leak answer keys or private metadata', () {
      final attempt = ExamAttempt(
        id: 'attempt_abc',
        dateTime: DateTime.now(),
        selectedClasses: const ['GW'],
        totalQuestions: 40,
        pointsScored: 35,
        scorePercentage: 87.5,
        isPassed: true,
        requiresReview: false,
        unresolvedQuestions: 0,
      );

      final json = attempt.toJson();
      expect(json.containsKey('correctOptionIds'), isFalse);
      expect(json.containsKey('correctAnswers'), isFalse);
      expect(json.containsKey('private_key'), isFalse);
      expect(json.containsKey('answerKey'), isFalse);
    });

    // 13. Dynamic Firebase backend URL configuration
    test('13. Dynamic backend URL configuration updates ApiConfig.baseUrl cleanly without hardcoding', () {
      const dynamicUrl = 'https://custom-driving-school-backend.vercel.app';
      ApiConfig.setBaseUrl(dynamicUrl);

      expect(ApiConfig.baseUrl, equals(dynamicUrl));
      expect(ApiConfig.questionsUrl, equals('$dynamicUrl/api/questions'));
      expect(ApiConfig.questionCheckUrl('AT_GW_464'), equals('$dynamicUrl/api/questions/AT_GW_464/check'));
      expect(ApiConfig.examSubmitUrl, equals('$dynamicUrl/api/exams/submit'));
    });
  });
}
