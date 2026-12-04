import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_providers.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/question_detail_screen.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';

class _FakeEnglishNotifier extends LanguagePreferenceNotifier {
  @override
  AppLanguage build() => AppLanguage.english;
}

void main() {
  group('Phase 12 — Bilingual Question & Supabase Image Screen Integration Tests', () {
    const bilingualQuestion = Question(
      id: 'AT_GW_464',
      originalQuestionId: '464',
      questionNumber: 464,
      drivingClassId: 'GW',
      topicId: 1,
      topic: 'Verkehrszeichen',
      subTopic: 'Gefahrenzeichen',
      classification: 'Hauptfrage',
      points: 3,
      text: 'What does this sign indicate?',
      textDe: 'Was zeigt dieses Zeichen an?',
      textEn: 'What does this sign indicate?',
      mediaUrl:
          'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/GW/12800Z.jpg',
      selectionMode: QuestionSelectionMode.multiple,
      options: [
        QuestionAnswerOption(
          id: 'A',
          originalOptionId: 'a-1383',
          text: 'It announces a pedestrian zone',
          textDe: 'Es kündigt eine Fußgängerzone an',
          textEn: 'It announces a pedestrian zone',
        ),
        QuestionAnswerOption(
          id: 'B',
          originalOptionId: 'a-1384',
          text: 'It indicates an encounter zone',
          textDe: 'Es zeigt eine Begegnungszone an',
          textEn: 'It indicates an encounter zone',
        ),
      ],
    );

    testWidgets('Renders bilingual question statement with English and German texts', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
          ],
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: bilingualQuestion,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check English question statement
      expect(find.text('What does this sign indicate?'), findsOneWidget);

      // Check German question statement
      expect(find.text('Was zeigt dieses Zeichen an?'), findsOneWidget);

      // Check German language tag
      expect(find.text('DE'), findsOneWidget);
    });

    testWidgets('Renders bilingual options with English and German translations', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
          ],
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: bilingualQuestion,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check English options
      expect(find.text('It announces a pedestrian zone'), findsOneWidget);
      expect(find.text('It indicates an encounter zone'), findsOneWidget);

      // Check German options
      expect(find.text('Es kündigt eine Fußgängerzone an'), findsOneWidget);
      expect(find.text('Es zeigt eine Begegnungszone an'), findsOneWidget);
    });

    testWidgets('Renders metadata badges: Topic, Subtopic, Classification, and Points', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
          ],
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: bilingualQuestion,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Topic 1: Traffic Signs'), findsOneWidget);
      expect(find.text('Danger Warning Signs'), findsOneWidget);
      expect(find.text('Main Question'), findsOneWidget);
      expect(find.text('3 Points'), findsOneWidget);
    });

    testWidgets('Renders Image.network with resolved public Supabase CDN URL', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
          ],
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: bilingualQuestion,
            ),
          ),
        ),
      );
      await tester.pump();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);

      final Image imageWidget = tester.widget(imageFinder);
      expect(imageWidget.image, isA<NetworkImage>());
      final NetworkImage networkImage = imageWidget.image as NetworkImage;
      expect(
        networkImage.url,
        'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/GW/12800Z.jpg',
      );
    });

    testWidgets(
      'Middle side arrows navigate between previous and next questions and hide raw document IDs',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(420, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const q18 = Question(
          id: 'AT_GW_18',
          questionNumber: 18,
          drivingClassId: 'GW',
          topicId: 13,
          topic: 'Überholen',
          subTopic: 'Überholen',
          text: 'Question 18 statement',
          textDe: 'Frage 18 Text',
          textEn: 'Question 18 statement',
        );
        const q19 = Question(
          id: 'AT_GW_19',
          questionNumber: 19,
          drivingClassId: 'GW',
          topicId: 13,
          topic: 'Überholen',
          text: 'Question 19 statement',
          textDe: 'Frage 19 Text',
          textEn: 'Question 19 statement',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
              classQuestionsProvider('GW').overrideWith(
                (ref) async => const [q18, q19],
              ),
            ],
            child: const MaterialApp(
              home: QuestionDetailScreen(
                questionNumber: 18,
                questionId: 'AT_GW_18',
                initialQuestion: q18,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Question #18'), findsOneWidget);
        expect(find.text('AT_GW_18'), findsNothing);
        expect(find.text('Topic 13: Overtaking'), findsOneWidget);
        // Duplicate subTopic equal to topic is hidden cleanly
        expect(find.text('Overtaking'), findsNothing);
        expect(find.text('Überholen'), findsNothing);
        expect(find.byKey(const ValueKey('question_prev_button')), findsNothing);
        expect(find.byKey(const ValueKey('question_next_button')), findsOneWidget);

        // Tap right arrow -> navigates to Question #19
        await tester.tap(find.byKey(const ValueKey('question_next_button')));
        await tester.pumpAndSettle();

        expect(find.text('Question #19'), findsOneWidget);
        expect(find.text('Question 19 statement'), findsOneWidget);
        expect(find.byKey(const ValueKey('question_prev_button')), findsOneWidget);
        expect(find.byKey(const ValueKey('question_next_button')), findsNothing);

        // Tap left arrow -> navigates back to Question #18
        await tester.tap(find.byKey(const ValueKey('question_prev_button')));
        await tester.pumpAndSettle();

        expect(find.text('Question #18'), findsOneWidget);
      },
    );
  });
}
