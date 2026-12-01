import 'package:flutter_test/flutter_test.dart';
import 'package:driving_school_mobile_app/features/learning/data/firestore_query_strategy.dart';
import 'package:driving_school_mobile_app/features/learning/data/models/firestore_question_dto.dart';
import 'package:driving_school_mobile_app/features/learning/data/question_mapper.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';

void main() {
  group('Canonical Dataset — FirestoreMediaDto & Supabase URL Resolution', () {
    test('Resolves public Supabase CDN URL with explicit bucket and storagePath', () {
      const media = FirestoreMediaDto(
        provider: 'supabase',
        bucket: 'question-images',
        storagePath: 'topics/GW/12800Z.jpg',
        type: 'image/jpeg',
        width: 1013,
        height: 675,
        aspectRatio: 1.50074,
      );

      expect(
        media.resolvedPublicUrl,
        'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/GW/12800Z.jpg',
      );
      expect(media.width, 1013);
      expect(media.height, 675);
      expect(media.aspectRatio, 1.50074);
    });

    test('Falls back to default question-images bucket if bucket is null or empty', () {
      const mediaNullBucket = FirestoreMediaDto(
        storagePath: 'topics/B/car_engine.jpg',
      );
      expect(
        mediaNullBucket.resolvedPublicUrl,
        'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/B/car_engine.jpg',
      );

      const mediaEmptyBucket = FirestoreMediaDto(
        bucket: '   ',
        storagePath: 'topics/GW/sign.png',
      );
      expect(
        mediaEmptyBucket.resolvedPublicUrl,
        'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/GW/sign.png',
      );
    });

    test('Returns existing HTTP/HTTPS URL directly if provided', () {
      const media = FirestoreMediaDto(
        url: 'https://custom-cdn.example.com/images/test.jpg',
        storagePath: 'topics/GW/ignored.jpg',
      );
      expect(media.resolvedPublicUrl, 'https://custom-cdn.example.com/images/test.jpg');
    });

    test('Returns null when storagePath is null, empty, or whitespace', () {
      const mediaNull = FirestoreMediaDto(storagePath: null);
      expect(mediaNull.resolvedPublicUrl, isNull);

      const mediaEmpty = FirestoreMediaDto(storagePath: '');
      expect(mediaEmpty.resolvedPublicUrl, isNull);

      const mediaWhitespace = FirestoreMediaDto(storagePath: '   ');
      expect(mediaWhitespace.resolvedPublicUrl, isNull);
    });

    test('FirestoreMediaDto serialization round-trip preserves all properties', () {
      const original = FirestoreMediaDto(
        provider: 'supabase',
        bucket: 'question-images',
        storagePath: 'topics/GW/12800Z.jpg',
        type: 'image/jpeg',
        width: 1013,
        height: 675,
        aspectRatio: 1.50074,
      );

      final json = original.toJson();
      final fromJson = FirestoreMediaDto.fromJson(json);

      expect(fromJson, equals(original));
      expect(fromJson.provider, 'supabase');
      expect(fromJson.bucket, 'question-images');
      expect(fromJson.storagePath, 'topics/GW/12800Z.jpg');
      expect(fromJson.type, 'image/jpeg');
      expect(fromJson.width, 1013);
      expect(fromJson.height, 675);
      expect(fromJson.aspectRatio, 1.50074);
    });
  });

  group('Canonical Dataset — Bilingual Support & Option Mapping', () {
    test('FirestoreOptionDto preserves German and English option texts and originalOptionId', () {
      final rawOption = {
        'id': 'A',
        'originalOptionId': 'a-1383',
        'text': 'It announces a pedestrian zone',
        'textDe': 'Es kündigt eine Fußgängerzone an',
        'textEn': 'It announces a pedestrian zone',
      };

      final dto = FirestoreOptionDto.fromJson(rawOption);
      expect(dto.id, 'A');
      expect(dto.originalOptionId, 'a-1383');
      expect(dto.text, 'It announces a pedestrian zone');
      expect(dto.textDe, 'Es kündigt eine Fußgängerzone an');
      expect(dto.textEn, 'It announces a pedestrian zone');

      final serialized = dto.toJson();
      expect(serialized['id'], 'A');
      expect(serialized['originalOptionId'], 'a-1383');
      expect(serialized['textDe'], 'Es kündigt eine Fußgängerzone an');
      expect(serialized['textEn'], 'It announces a pedestrian zone');
    });

    test('QuestionAnswerOption domain model preserves bilingual options and originalOptionId', () {
      const option = QuestionAnswerOption(
        id: 'B',
        originalOptionId: 'a-1384',
        text: 'It indicates an encounter zone',
        textDe: 'Es zeigt eine Begegnungszone an',
        textEn: 'It indicates an encounter zone',
        isCorrect: null,
      );

      final json = option.toJson();
      final fromJson = QuestionAnswerOption.fromJson(json);

      expect(fromJson, equals(option));
      expect(fromJson.id, 'B');
      expect(fromJson.originalOptionId, 'a-1384');
      expect(fromJson.textDe, 'Es zeigt eine Begegnungszone an');
      expect(fromJson.textEn, 'It indicates an encounter zone');
      expect(fromJson.isCorrect, isNull);
    });
  });

  group('Canonical Dataset — FirestoreQuestionDto Round-Trip & Mapping', () {
    final canonicalRawDoc = {
      'id': 'AT_GW_464',
      'originalQuestionId': '464',
      'questionNumber': 464,
      'moduleCode': 'GW',
      'licenceCategory': 'GENERAL',
      'countryCode': 'AT',
      'countryName': 'Austria',
      'topicId': 1,
      'topic': 'Verkehrszeichen',
      'subTopic': 'Gefahrenzeichen',
      'classification': 'Hauptfrage',
      'points': 3,
      'questionType': 'multiple_choice',
      'selectionMode': 'multiple',
      'isActive': true,
      'questionText': 'What does this sign indicate?',
      'questionTextDe': 'Was zeigt dieses Zeichen an?',
      'questionTextEn': 'What does this sign indicate?',
      'options': [
        {
          'id': 'A',
          'originalOptionId': 'a-1383',
          'text': 'It announces a pedestrian zone',
          'textDe': 'Es kündigt eine Fußgängerzone an',
          'textEn': 'It announces a pedestrian zone',
        },
        {
          'id': 'B',
          'originalOptionId': 'a-1384',
          'text': 'It indicates an encounter zone',
          'textDe': 'Es zeigt eine Begegnungszone an',
          'textEn': 'It indicates an encounter zone',
        },
      ],
      'translations': {
        'de': {
          'languageCode': 'de',
          'questionText': 'Was zeigt dieses Zeichen an?',
        },
      },
      'metadata': {
        'catalogSize': 1415,
        'source': 'powerdrive_austria',
        'version': '2026.1',
      },
      'media': {
        'provider': 'supabase',
        'bucket': 'question-images',
        'storagePath': 'topics/GW/12800Z.jpg',
        'type': 'image/jpeg',
        'width': 1013,
        'height': 675,
        'aspectRatio': 1.50074,
      },
    };

    test('FirestoreQuestionDto parses all canonical fields accurately', () {
      final dto = FirestoreQuestionDto.fromJson(canonicalRawDoc);

      expect(dto.id, 'AT_GW_464');
      expect(dto.originalQuestionId, '464');
      expect(dto.questionNumber, 464);
      expect(dto.moduleCode, 'GW');
      expect(dto.licenceCategory, 'GENERAL');
      expect(dto.topicId, 1);
      expect(dto.topic, 'Verkehrszeichen');
      expect(dto.subTopic, 'Gefahrenzeichen');
      expect(dto.classification, 'Hauptfrage');
      expect(dto.points, 3);
      expect(dto.questionType, 'multiple_choice');
      expect(dto.selectionMode, 'multiple');
      expect(dto.isActive, isTrue);
      expect(dto.questionText, 'What does this sign indicate?');
      expect(dto.questionTextDe, 'Was zeigt dieses Zeichen an?');
      expect(dto.questionTextEn, 'What does this sign indicate?');
      expect(dto.options.length, 2);
      expect(dto.options[0].originalOptionId, 'a-1383');
      expect(dto.options[0].textDe, 'Es kündigt eine Fußgängerzone an');
      expect(dto.translations, isNotNull);
      expect(dto.translations!['de']['questionText'], 'Was zeigt dieses Zeichen an?');
      expect(dto.metadata!['catalogSize'], 1415);
      expect(dto.media, isNotNull);
      expect(dto.media!.storagePath, 'topics/GW/12800Z.jpg');
    });

    test('QuestionMapper converts DTO to domain model without data loss', () {
      final dto = FirestoreQuestionDto.fromJson(canonicalRawDoc);
      final question = QuestionMapper.toDomain(dto);

      expect(question.id, 'AT_GW_464');
      expect(question.originalQuestionId, '464');
      expect(question.questionNumber, 464);
      expect(question.drivingClassId, 'GW');
      expect(question.topicId, 1);
      expect(question.topic, 'Verkehrszeichen');
      expect(question.subTopic, 'Gefahrenzeichen');
      expect(question.classification, 'Hauptfrage');
      expect(question.points, 3);
      expect(question.text, 'What does this sign indicate?');
      expect(question.textDe, 'Was zeigt dieses Zeichen an?');
      expect(question.textEn, 'What does this sign indicate?');
      expect(question.selectionMode, QuestionSelectionMode.multiple);
      expect(question.requiresImage, isTrue);
      expect(
        question.mediaUrl,
        'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/topics/GW/12800Z.jpg',
      );
      expect(question.options.length, 2);
      expect(question.options[0].id, 'A');
      expect(question.options[0].originalOptionId, 'a-1383');
      expect(question.options[0].textDe, 'Es kündigt eine Fußgängerzone an');
      expect(question.options[0].isCorrect, isNull);
      expect(question.options[1].id, 'B');
      expect(question.options[1].originalOptionId, 'a-1384');
      expect(question.options[1].isCorrect, isNull);
      expect(question.learningUnitId, 'topic_1');
    });

    test('Question domain model serialization round-trip preserves all canonical fields', () {
      final dto = FirestoreQuestionDto.fromJson(canonicalRawDoc);
      final question = QuestionMapper.toDomain(dto);

      final json = question.toJson();
      final reconstructed = Question.fromJson(json);

      expect(reconstructed, equals(question));
      expect(reconstructed.topicId, 1);
      expect(reconstructed.points, 3);
      expect(reconstructed.subTopic, 'Gefahrenzeichen');
      expect(reconstructed.classification, 'Hauptfrage');
      expect(reconstructed.textDe, 'Was zeigt dieses Zeichen an?');
      expect(reconstructed.options.first.originalOptionId, 'a-1383');
    });

    test('Answer key leakage prevention: isCorrect is stripped even if injected in JSON', () {
      final tamperedDoc = Map<String, dynamic>.from(canonicalRawDoc);
      tamperedDoc['options'] = [
        {
          'id': 'A',
          'text': 'Option A',
          'isCorrect': true,
        },
        {
          'id': 'B',
          'text': 'Option B',
          'isCorrect': false,
        },
      ];
      tamperedDoc['correctOptionIds'] = ['A'];
      tamperedDoc['explanation'] = 'Leaked explanation';

      final question = QuestionMapper.fromFirestore(tamperedDoc);
      for (final opt in question.options) {
        expect(opt.isCorrect, isNull, reason: 'isCorrect must be stripped and set to null');
      }
    });
  });

  group('Canonical Dataset — Query Strategy & Pagination Construction', () {
    test('Builds filter without obsolete languageCode', () {
      final gwFilter = FirestoreQueryStrategy.buildQuestionsFilter(drivingClassId: 'GW');
      expect(gwFilter['moduleCode'], 'GW');
      expect(gwFilter['isActive'], isTrue);
      expect(gwFilter.containsKey('languageCode'), isFalse);

      final bTopicFilter = FirestoreQueryStrategy.buildQuestionsFilter(
        drivingClassId: 'B',
        topicId: 50,
      );
      expect(bTopicFilter['moduleCode'], 'B');
      expect(bTopicFilter['topicId'], 50);
      expect(bTopicFilter['isActive'], isTrue);
      expect(bTopicFilter.containsKey('languageCode'), isFalse);
    });

    test('Resolves moduleCode for GW, B, and GENERAL consistently', () {
      expect(FirestoreQueryStrategy.resolveModuleCodeForClass('GW'), 'GW');
      expect(FirestoreQueryStrategy.resolveModuleCodeForClass('B'), 'B');
      expect(FirestoreQueryStrategy.resolveModuleCodeForClass('GENERAL'), 'GW');
      expect(FirestoreQueryStrategy.resolveModuleCodeForClass('gw'), 'GW');
      expect(FirestoreQueryStrategy.resolveModuleCodeForClass('b'), 'B');
    });
  });
}
