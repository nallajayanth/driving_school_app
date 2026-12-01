import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:driving_school_mobile_app/features/about/presentation/about_screen.dart';
import 'package:driving_school_mobile_app/features/legal/presentation/legal_document_screen.dart';
import 'package:driving_school_mobile_app/features/settings/presentation/settings_screen.dart';
import 'package:driving_school_mobile_app/features/support/presentation/help_support_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

Widget _localizedDe(Widget home) {
  return MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void main() {
  group('Settings & Auxiliary Screens Tests', () {
    testWidgets('SettingsScreen renders user preferences and app info without internal storage or backend details', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(child: _localizedDe(const SettingsScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('App-Einstellungen'), findsOneWidget);
      expect(find.text('Sprache & Lokalisierung'), findsOneWidget);
      expect(find.text('App-Informationen'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
      expect(find.text('Speicher & Cache'), findsNothing);
      expect(find.text('Vercel Node.js API (Aktiv)'), findsNothing);
      expect(find.text('Google Cloud Firestore'), findsNothing);
    });

    testWidgets('HelpSupportScreen renders contact info and exam rules without FAQ', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_localizedDe(const HelpSupportScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Hilfe & Support'), findsOneWidget);
      expect(find.text('Powerdrive Support-Desk'), findsOneWidget);
      expect(find.text('info@arishnaiotsolutions.com'), findsOneWidget);
      expect(find.text('Prüfungsregeln in Österreich'), findsOneWidget);
      expect(find.text('Häufig gestellte Fragen (FAQ)'), findsNothing);
      expect(
        find.text('Wie funktioniert die serverseitige Auswertung?'),
        findsNothing,
      );
      expect(
        find.text('Wie kann ich mein Benutzerkonto oder meine Daten löschen?'),
        findsNothing,
      );
    });

    testWidgets('AboutScreen renders version, syllabus, and publisher metadata without internal cloud specs', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_localizedDe(const AboutScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Über Powerdrive'), findsOneWidget);
      expect(find.text('Powerdrive Learning'), findsOneWidget);
      expect(find.text('Version 1.0.0'), findsOneWidget);
      expect(find.text('Amtlicher Prüfungsstoff'), findsOneWidget);
      expect(find.text('Arshina IoT Solutions'), findsOneWidget);
      expect(find.text('Cloud-Architektur'), findsNothing);
      expect(find.text('com.arshina.powerdrive_learning'), findsNothing);
    });

    testWidgets(
      'LegalDocumentScreen renders Privacy Policy and Terms correctly',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(450, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          _localizedDe(
            const LegalDocumentScreen(documentType: LegalDocumentType.privacy),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Datenschutzerklärung'), findsOneWidget);
        expect(find.text('Datenschutz bei Powerdrive'), findsOneWidget);
        expect(find.text('1. Verantwortlicher und Geltungsbereich'), findsOneWidget);

        await tester.pumpWidget(
          _localizedDe(
            const LegalDocumentScreen(documentType: LegalDocumentType.terms),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Nutzungsbedingungen (AGB)'), findsOneWidget);
        expect(find.text('Allgemeine Geschäftsbedingungen'), findsOneWidget);
        expect(
          find.text('1. Geltungsbereich & Vertragsgegenstand'),
          findsOneWidget,
        );
      },
    );
  });
}
