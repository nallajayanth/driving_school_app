import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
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

      expect(find.text('Topic 1: Verkehrszeichen'), findsOneWidget);
      expect(find.text('Gefahrenzeichen'), findsOneWidget);
      expect(find.text('Hauptfrage'), findsOneWidget);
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
  });
}
