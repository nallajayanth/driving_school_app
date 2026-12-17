// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Powerdrive Learning';

  @override
  String get appShortTitle => 'Powerdrive';

  @override
  String get appTagline => 'Österreichische Fahrschul-Lernplattform';

  @override
  String get navDashboard => 'Übersicht';

  @override
  String get navLearning => 'Lernen';

  @override
  String get navPreCheck => 'Vorprüfung';

  @override
  String get navProgress => 'Fortschritt';

  @override
  String get backTooltip => 'Zurück';

  @override
  String get switchLanguageTooltip => 'Sprache wechseln';

  @override
  String get myProfileTooltip => 'Mein Profil';

  @override
  String get aboutPowerdriveTooltip => 'Über Powerdrive';

  @override
  String get editProfileTooltip => 'Profil bearbeiten';

  @override
  String get bookmarkQuestionTooltip => 'Frage merken';

  @override
  String get removeBookmarkTooltip => 'Lesezeichen entfernen';

  @override
  String get exitExamTooltip => 'Prüfung beenden';

  @override
  String get closeResultTooltip => 'Ergebnis schließen';

  @override
  String get clearFilterTooltip => 'Themenfilter aufheben';

  @override
  String get togglePasswordVisibilityTooltip => 'Passwort ein-/ausblenden';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonReset => 'Zurücksetzen';

  @override
  String get commonPrevious => 'Zurück';

  @override
  String get commonNext => 'Weiter';

  @override
  String get commonFinish => 'Beenden';

  @override
  String get commonResume => 'Fortsetzen';

  @override
  String get commonStudent => 'Fahrschüler';

  @override
  String get commonNotSet => 'Nicht hinterlegt';

  @override
  String commonQuestionsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fragen',
      one: 'Frage',
    );
    return '$_temp0';
  }

  @override
  String commonPointsCount(int count) {
    return '$count Punkte';
  }

  @override
  String get authLoginWelcome => 'Willkommen zurück';

  @override
  String get authLoginSubtitle =>
      'Melden Sie sich an, um Ihre österreichische Theorieausbildung fortzusetzen';

  @override
  String get authEmailLabel => 'E-Mail-Adresse';

  @override
  String get authEmailHint => 'name@beispiel.at';

  @override
  String get authEmailRequired => 'Bitte geben Sie Ihre E-Mail-Adresse ein.';

  @override
  String get authEmailInvalid =>
      'Bitte geben Sie eine gültige E-Mail-Adresse ein.';

  @override
  String get authPasswordLabel => 'Passwort';

  @override
  String get authForgotPassword => 'Passwort vergessen?';

  @override
  String get authPasswordRequired => 'Bitte geben Sie Ihr Passwort ein.';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authOrDivider => 'ODER';

  @override
  String get authContinueWithGoogle => 'Mit Google fortfahren';

  @override
  String get authNoAccount => 'Noch kein Konto?';

  @override
  String get authRegisterNow => 'Jetzt registrieren';

  @override
  String get authExploreDemoMode => 'Demo-Modus testen (Offline)';

  @override
  String get authRegisterTitle => 'Konto erstellen';

  @override
  String get authRegisterSubtitle =>
      'Starten Sie Ihre Vorbereitung auf die österreichische Führerscheinprüfung';

  @override
  String get authFullNameLabel => 'Vollständiger Name';

  @override
  String get authFullNameHint => 'z. B. Max Mustermann';

  @override
  String get authNameRequired => 'Bitte geben Sie Ihren Namen ein.';

  @override
  String get authPasswordMinLabel => 'Passwort (mind. 6 Zeichen)';

  @override
  String get authPasswordMinError =>
      'Das Passwort muss mindestens 6 Zeichen lang sein.';

  @override
  String get authConfirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get authPasswordsMismatch => 'Passwörter stimmen nicht überein.';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authAlreadyHaveAccount => 'Sie haben bereits ein Konto?';

  @override
  String get authSignInLink => 'Anmelden';

  @override
  String get authForgotTitle => 'Passwort zurücksetzen';

  @override
  String get authForgotSubtitle =>
      'Geben Sie Ihre registrierte E-Mail-Adresse ein und wir senden Ihnen einen Link zum Zurücksetzen.';

  @override
  String get authResetEmailSentTitle => 'E-Mail zum Zurücksetzen gesendet';

  @override
  String authResetEmailSentBody(String email) {
    return 'Bitte prüfen Sie Ihr Postfach unter $email und folgen Sie den Anweisungen zum Zurücksetzen Ihres Passworts.';
  }

  @override
  String get authBackToSignIn => 'Zurück zur Anmeldung';

  @override
  String get authSendResetLink => 'Link senden';

  @override
  String get authErrInvalidCredentials =>
      'Ungültige E-Mail-Adresse oder falsches Passwort. Bitte prüfen Sie Ihre Eingaben.';

  @override
  String get authErrEmailInUse =>
      'Für diese E-Mail-Adresse existiert bereits ein Konto.';

  @override
  String get authErrWeakPassword =>
      'Das Passwort ist zu schwach. Bitte verwenden Sie mindestens 6 Zeichen.';

  @override
  String get authErrUserDisabled =>
      'Dieses Benutzerkonto wurde deaktiviert. Bitte kontaktieren Sie den Support.';

  @override
  String get authErrNetwork =>
      'Netzwerkfehler. Bitte überprüfen Sie Ihre Internetverbindung.';

  @override
  String get authErrGoogleCancelled => 'Google-Anmeldung wurde abgebrochen.';

  @override
  String get authErrGoogleConfig =>
      'Google-Anmeldekonfigurationsfehler. Bitte überprüfen Sie die App-Signatur.';

  @override
  String get authErrGeneric =>
      'Ein unerwarteter Anmeldefehler ist aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get dashboardLiveBanner => 'Offizielle Österreich-Plattform · Aktiv';

  @override
  String get dashboardDemoBanner => 'Entwicklungsmodus · Lokale Demodaten';

  @override
  String dashboardWelcomeUser(String userName) {
    return 'Willkommen, $userName!';
  }

  @override
  String get dashboardRoleCandidate => 'Theorie-Kandidat';

  @override
  String get dashboardIntroText =>
      'Schön, dass Sie da sind! Wählen Sie, wie Sie fortfahren möchten:';

  @override
  String get dashboardContinueLearning => 'Lernen fortsetzen';

  @override
  String dashboardResumeQuestion(int number, String module) {
    return 'Frage #$number ($module) fortsetzen';
  }

  @override
  String get dashboardActionPracticeTitle => 'Prüfungsfragen üben';

  @override
  String get dashboardActionPracticeSubtitle =>
      'Offizielle GW- & Klasse-B-Theoriemodule lernen';

  @override
  String get dashboardActionPreCheckTitle => 'Vorprüfung starten';

  @override
  String get dashboardActionPreCheckSubtitle =>
      'Zeitgesteuerte 30-Minuten-Vorprüfung mit Sofortauswertung';

  @override
  String get dashboardActionStatsTitle => 'Vorprüfungs-Statistiken';

  @override
  String get dashboardActionStatsSubtitle =>
      'Bisherige Versuche, Punkte & Reife prüfen';

  @override
  String get dashboardProgressTitle => 'Ihr Lernfortschritt';

  @override
  String get dashboardProgressViewDetails => 'Alle Statistiken anzeigen';

  @override
  String get dashboardBox0Title => 'Box 0';

  @override
  String get dashboardBox0Label => 'Neu oder nicht richtig';

  @override
  String get dashboardSubject1Title => 'Fach 1';

  @override
  String get dashboardSubject1Label => '1x richtig';

  @override
  String get dashboardSubject2Title => 'Fach 2';

  @override
  String get dashboardSubject2Label => '2x in Folge richtig';

  @override
  String get dashboardSubject3Title => 'Fach 3';

  @override
  String get dashboardSubject3Label => 'Prüfungsreif';

  @override
  String get dashboardTipLabel => 'LERNTIPP';

  @override
  String get dashboardTipText =>
      'Tipp: Sie können jederzeit zur Vorprüfung wechseln, um Ihren Wissensstand zu testen!';

  @override
  String get dashboardErrorLoadProgress =>
      'Lernfortschritt konnte nicht geladen werden';

  @override
  String get learningLiveBanner => 'Amtlicher Österreich-Katalog · Aktiv';

  @override
  String get learningDemoBanner => 'Entwicklungsmodus · Lokale Demodaten';

  @override
  String get learningHeaderTitle => 'Ihre Lerneinheiten im Überblick';

  @override
  String get learningQuestionNumberLabel => 'Fragennummer:';

  @override
  String get learningSearchHint => 'z. B. 1278';

  @override
  String get learningCallButton => 'Aufrufen';

  @override
  String get learningEnterQuestionNumberError =>
      'Bitte geben Sie eine Fragennummer ein';

  @override
  String get learningValidNumberError =>
      'Bitte geben Sie eine gültige Zahl ein (z. B. 1278)';

  @override
  String learningQuestionNotFound(int number) {
    return 'Frage #$number wurde im Katalog nicht gefunden.';
  }

  @override
  String learningFailedToLoadClasses(String error) {
    return 'Klassen konnten nicht geladen werden: $error';
  }

  @override
  String learningClassLabel(String code) {
    return 'Klasse $code';
  }

  @override
  String get learningClassGwDesc => 'Österreichisches Grundwissen (GW)';

  @override
  String get learningClassBDesc => 'Österreichische Theorie Klasse B (PKW)';

  @override
  String learningContinueBannerQuestion(int number, String module) {
    return 'Frage #$number ($module)';
  }

  @override
  String learningTabQuestions(int count) {
    return 'Fragen ($count)';
  }

  @override
  String learningTabTopics(int count) {
    return 'Themen ($count)';
  }

  @override
  String learningTabBookmarks(int count) {
    return 'Gemerkt ($count)';
  }

  @override
  String get learningNoUnitsAvailable =>
      'Keine Lerneinheiten für diese Klasse verfügbar';

  @override
  String get learningFailedLoadBookmarks =>
      'Lesezeichen konnten nicht geladen werden';

  @override
  String get learningNoBookmarksTitle => 'Noch keine gemerkten Fragen';

  @override
  String get learningNoBookmarksSubtitle =>
      'Tippen Sie bei einer Frage in GW oder Klasse B auf das Lesezeichen-Symbol, um sie hier zu speichern.';

  @override
  String learningBookmarkedQuestionsHeader(int count) {
    return 'Gemerkte Fragen ($count)';
  }

  @override
  String get learningAcrossClasses => 'Aus GW & Klasse B';

  @override
  String learningFilteredByTopic(String topic) {
    return 'Gefiltert nach Thema: $topic';
  }

  @override
  String learningCategoryQuestionsHeader(String code) {
    return 'Fragen Kategorie $code';
  }

  @override
  String learningQuestionsCountBadge(int count) {
    return '$count Fragen';
  }

  @override
  String get learningNoQuestionsFilter =>
      'Keine Fragen entsprechen dem aktuellen Filter';

  @override
  String learningPaginationLabel(
    int page,
    int totalPages,
    int start,
    int end,
    int total,
  ) {
    return 'Seite $page von $totalPages ($start–$end von $total)';
  }

  @override
  String get learningMultiBadge => 'Mehrfach';

  @override
  String get learningSingleBadge => 'Einfach';

  @override
  String get learningStatusReviewed => 'Gelernt';

  @override
  String get learningStatusInProgress => 'In Arbeit';

  @override
  String get learningStatusViewed => 'Angesehen';

  @override
  String get learningFailedLoadQuestions =>
      'Katalogfragen konnten nicht geladen werden';

  @override
  String get learningFailedLoadUnits =>
      'Lerneinheiten konnten nicht geladen werden';

  @override
  String learningExamReadyBadge(int ready, int total) {
    return '$ready / $total Prüfungsreif';
  }

  @override
  String get learningPhaseStartUp => 'Startphase';

  @override
  String get learningPhaseInProgress => 'In Bearbeitung';

  @override
  String get learningPhaseNearlyReady => 'Fast bereit';

  @override
  String get learningPhaseExamReady => 'Prüfungsreif';

  @override
  String questionTitle(int number) {
    return 'Frage #$number';
  }

  @override
  String questionNotFoundTitle(int number) {
    return 'Frage #$number nicht gefunden';
  }

  @override
  String get questionNotFoundSubtitle =>
      'Bitte prüfen Sie die Fragennummer oder wählen Sie ein anderes Thema im Katalog.';

  @override
  String get questionErrorLoading => 'Fehler beim Laden der Frage';

  @override
  String get questionMultipleChoice => 'Mehrfachauswahl';

  @override
  String get questionSingleChoice => 'Einfachauswahl';

  @override
  String get questionReviewedBadge => 'Gelernt ✓';

  @override
  String get questionMarkAsReviewed => 'Als gelernt markieren';

  @override
  String questionTopicLabel(int id, String topic) {
    return 'Thema $id: $topic';
  }

  @override
  String get questionTranslatingOnDevice => 'Frage wird übersetzt...';

  @override
  String get questionAiTranslationBadge => 'KI-Übersetzung';

  @override
  String get questionShowTranslationEn => 'Übersetzung anzeigen (EN)';

  @override
  String get questionShowOriginalDe => 'Original anzeigen (DE)';

  @override
  String get questionEnglishUnavailableWarning =>
      'Englische Übersetzung für diese Frage nicht verfügbar · Zeige deutsches Original';

  @override
  String get questionImageUnavailable => 'Bildillustration nicht verfügbar';

  @override
  String get questionSelectAllCorrect => 'Wählen Sie alle richtigen Antworten:';

  @override
  String get questionSelectSingleCorrect => 'Wählen Sie die richtige Antwort:';

  @override
  String questionSelectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get questionUnknownModeNotice =>
      'Hinweis: Der Auswahlmodus dieser Frage ist ungeprüft. Optionen können nicht ausgewählt werden.';

  @override
  String get questionCorrectAnswerLabel => 'Richtige Antwort';

  @override
  String get questionIncorrectSelectionLabel => 'Ihre Auswahl (falsch)';

  @override
  String get questionResultCorrectTitle => 'Richtig! Gut gemacht.';

  @override
  String get questionResultIncorrectTitle => 'Falsche Antwort';

  @override
  String get questionMultipleHint =>
      'Prüfen Sie die grün markierten Antworten. In Österreich müssen alle richtigen Antworten ohne falsche Auswahl gewählt werden.';

  @override
  String get questionSingleHint =>
      'Prüfen Sie die oben grün markierte richtige Antwort.';

  @override
  String get questionTryAgain => 'Erneut versuchen';

  @override
  String get questionChecking => 'Wird geprüft...';

  @override
  String get questionCheckAnswer => 'Antwort prüfen';

  @override
  String get questionResetSelections => 'Auswahl zurücksetzen';

  @override
  String get questionPracticeNotice =>
      'Hinweis: Fragenbeantwortung und interaktives Üben sind aktiviert. Die Prüfung erfolgt gegen die amtlichen Lösungsschlüssel, und Ihr Lernfortschritt wird automatisch gespeichert.';

  @override
  String get questionErrUnauthorized =>
      'Anmeldung erforderlich oder Sitzung abgelaufen. Bitte melden Sie sich erneut an.';

  @override
  String get questionErrKeyNotFound =>
      'Die Auswertung ist für diese Frage vorübergehend nicht verfügbar.';

  @override
  String get questionErrNetwork =>
      'Keine Verbindung zum Server. Bitte prüfen Sie Ihre Internetverbindung.';

  @override
  String get questionErrVerification =>
      'Antwort konnte nicht geprüft werden. Bitte prüfen Sie Ihre Internetverbindung.';

  @override
  String get preCheckOfficialBadge => 'OFFIZIELLE POWERDRIVE PRÜFUNG';

  @override
  String get preCheckTitle => 'Vorprüfung starten';

  @override
  String get preCheckSubtitle =>
      'Wählen Sie eine oder mehrere Prüfungsklassen aus, um Ihre Theorie-Vorprüfung zu starten.';

  @override
  String get preCheckAvailableClasses => 'Verfügbare Führerscheinklassen';

  @override
  String get preCheckUnableLoadClasses =>
      'Prüfungsklassen konnten nicht geladen werden';

  @override
  String preCheckClassItemTitle(String code, int count) {
    return '$code — $count Fragen';
  }

  @override
  String get preCheckClassGwDesc =>
      'Grundwissen (Allgemeines Wissen - 1.041 Fragen)';

  @override
  String get preCheckClassBDesc => 'Klasse B (Personenkraftwagen - 374 Fragen)';

  @override
  String preCheckTotalQuestions(int count) {
    return 'Gesamt: $count Fragen inklusive Zusatzfragen';
  }

  @override
  String get preCheckSelectAtLeastOne =>
      'Wählen Sie oben mindestens eine Klasse';

  @override
  String preCheckSelectedClasses(String classes) {
    return 'Ausgewählt: $classes';
  }

  @override
  String get preCheckBonusNote =>
      'Hinweis: Bei Auswahl mehrerer Klassen gelten automatisch die amtlichen kombinierten GW- und B-Prüfungsregeln.';

  @override
  String get examSessionTitle => 'Vorprüfung';

  @override
  String get examExitDialogTitle => 'Prüfung abbrechen?';

  @override
  String get examExitDialogMessage =>
      'Ihre bisherigen Antworten in dieser Prüfungssitzung werden nicht gespeichert.';

  @override
  String get examContinueButton => 'Prüfung fortsetzen';

  @override
  String get examExitButton => 'Beenden';

  @override
  String get examFinishDialogTitle => 'Prüfung abschließen';

  @override
  String examFinishDialogUnanswered(int answered, int total, int unanswered) {
    return 'Sie haben $answered von $total Fragen beantwortet.\n\n$unanswered Fragen sind noch unbeantwortet. Möchten Sie die Prüfung wirklich abschließen und abgeben?';
  }

  @override
  String examFinishDialogAllAnswered(int total) {
    return 'Sie haben alle $total Fragen beantwortet. Sind Sie bereit, Ihre Prüfung abzugeben?';
  }

  @override
  String get examReviewQuestionsButton => 'Fragen prüfen';

  @override
  String get examFinishAndSubmitButton => 'Abschließen & Abgeben';

  @override
  String get examSubmissionFailed =>
      'Übermittlung fehlgeschlagen. Bitte prüfen Sie Ihre Verbindung und versuchen Sie es erneut.';

  @override
  String get examNoQuestionsAvailable =>
      'Für die ausgewählten Klassen sind keine Fragen verfügbar.';

  @override
  String get examReturnButton => 'Zurück';

  @override
  String get examGoBackButton => 'Zurück';

  @override
  String get examDemoBanner => 'Vorprüfung · Zeitgesteuerte Auswertung';

  @override
  String get examTimeExpiredSubmitting =>
      'Die Zeit ist abgelaufen! Ihre Prüfung wird automatisch abgegeben...';

  @override
  String get examAutoSubmittedBadge =>
      'Nach Ablauf der 30-Minuten-Frist automatisch abgegeben';

  @override
  String examCounter(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get examSelectAllCorrectAnswers =>
      'Wählen Sie alle richtigen Antworten:';

  @override
  String get examSelectSingleCorrectAnswer =>
      'Wählen Sie die richtige Antwort:';

  @override
  String get examDiagramTitle => 'Verkehrssituation Theorie';

  @override
  String examDiagramSubtitle(String code) {
    return 'Straßenverkehrssituation in Österreich (Klasse $code)';
  }

  @override
  String get examAuthRequiredError =>
      'Sie müssen angemeldet sein, um eine Prüfung abzugeben.';

  @override
  String get examNetworkError =>
      'Netzwerkfehler: Der Prüfungsserver ist nicht erreichbar. Bitte prüfen Sie Ihre Internetverbindung.';

  @override
  String get examResultTitle => 'Prüfungsergebnis';

  @override
  String get examResultCompletedHeadline => 'Vorprüfung abgeschlossen!';

  @override
  String get examResultSummarySubtitle =>
      'Hier ist Ihre Zusammenfassung der Prüfungsergebnisse.';

  @override
  String get examResultDisclaimer =>
      'BEWERTUNGSHINWEIS: Der Übungsmodus folgt den offiziellen österreichischen Punktebewertungsregeln. Maßgeblich für den Führerscheinerwerb ist ausschließlich die behördliche Prüfung.';

  @override
  String get examResultScoreLabel => 'PRÜFUNGSERGEBNIS';

  @override
  String get examResultPendingReview => 'PRÜFUNG AUSSTEHEND';

  @override
  String get examResultStatusPending => 'Prüfung ausstehend';

  @override
  String get examResultStatusPassed => 'Bestanden';

  @override
  String get examResultStatusFailed => 'Nicht bestanden';

  @override
  String get examResultCorrect => 'Richtig';

  @override
  String get examResultPoints => 'Punkte';

  @override
  String get examResultTotalQuestions => 'Fragen gesamt';

  @override
  String get examResultClasses => 'Klassen';

  @override
  String get examResultReturnDashboard => 'Zurück zur Übersicht';

  @override
  String get examResultViewHistory => 'Prüfungsverlauf ansehen';

  @override
  String get examResultStartAnother => 'Weitere Vorprüfung starten';

  @override
  String examMistakesSectionTitle(int count) {
    return 'Fehlerüberprüfung ($count)';
  }

  @override
  String get examMistakesSubtitle =>
      'Prüfen Sie falsche oder unbeantwortete Fragen und tippen Sie, um die richtige Antwort anzuzeigen.';

  @override
  String get examNoMistakesTitle => 'Perfektes Ergebnis — keine Fehler!';

  @override
  String get examNoMistakesSubtitle =>
      'Sie haben alle Fragen dieser Vorprüfung richtig beantwortet.';

  @override
  String get examOutcomeIncorrectBadge => 'Falsch';

  @override
  String get examOutcomeUnansweredBadge => 'Unbeantwortet';

  @override
  String get examYourAnswerLabel => 'Ihre Antwort';

  @override
  String get examNoOptionSelected => 'Keine Antwort ausgewählt';

  @override
  String get examCheckCorrectAnswer => 'Richtige Antwort anzeigen';

  @override
  String get examCorrectAnswerHeading => 'Richtige Antwort';

  @override
  String get examLoadingCorrectAnswer => 'Antwort wird geladen...';

  @override
  String get examCorrectAnswerUnavailable =>
      'Antwort konnte aktuell nicht geladen werden. Bitte Internetverbindung prüfen.';

  @override
  String get examOpenQuestionDetail => 'Frage öffnen';

  @override
  String get examHistoryTitle => 'Ihre Vorprüfungen';

  @override
  String examHistoryFailedLoad(String error) {
    return 'Prüfungsverlauf konnte nicht geladen werden: $error';
  }

  @override
  String get examHistoryLiveBadge =>
      'VERIFIZIERTER PRÜFUNGSVERLAUF · SYNCHRONISIERT';

  @override
  String get examHistoryMockBadge =>
      'PRÜFUNGSSTATISTIK · HISTORISCHE VERSUCHE (DEMO)';

  @override
  String get examHistoryHeader => 'Vorprüfungs-Analysen';

  @override
  String examHistoryTotalTaken(int count) {
    return 'Abgelegte Prüfungen gesamt: $count';
  }

  @override
  String get examHistoryStartNew => 'Neue Vorprüfung starten';

  @override
  String get examHistoryTrendTitle => 'Leistungsverlauf';

  @override
  String get examHistoryScoreProgression => 'Ergebnisverlauf (%)';

  @override
  String get examHistoryTarget => 'Ziel: 80 %';

  @override
  String get examHistorySectionTitle => 'Prüfungsverlauf';

  @override
  String examHistoryPointsOf(int scored, int total) {
    return '$scored Punkte von $total';
  }

  @override
  String get examHistoryEmptyTitle => 'Noch keine Vorprüfungen abgelegt';

  @override
  String get examHistoryEmptySubtitle =>
      'Schließen Sie eine Vorprüfung ab, um Ihren Fortschritt und Leistungsverlauf zu verfolgen.';

  @override
  String get examHistoryTakeFirst => 'Erste Vorprüfung starten';

  @override
  String get progressLiveBadge =>
      'LIVE ÖSTERREICH-LERNAKTIVITÄT · SYNCHRONISIERT';

  @override
  String get progressOfflineCachedBadge =>
      'OFFLINE-MODUS · ZWISCHENGESPEICHERTE DATEN (EVTL. VERALTET)';

  @override
  String get progressDemoBadge => 'ENTWICKLUNGSVORSCHAU · DEMO-MODUS';

  @override
  String get progressTitle => 'Lernfortschritt';

  @override
  String get progressLiveSubtitle =>
      'Echtzeit-Überblick über Ihre geübten Fragen, Trefferquote, Themenfortschritt und Prüfungsergebnisse.';

  @override
  String get progressDemoSubtitle =>
      'Verfolgen Sie Ihre Lernstatistiken, Leitner-Verteilung und Themenfortschritte.';

  @override
  String get progressFailedLoad =>
      'Lernfortschritt konnte nicht geladen werden';

  @override
  String get progressFailedDemoLoad =>
      'Lernanalysen konnten nicht geladen werden';

  @override
  String get progressMetricAttempted => 'BEANTWORTET';

  @override
  String get progressMetricAttemptedSub => 'Fragen geübt';

  @override
  String get progressMetricViewed => 'ANGESEHEN';

  @override
  String get progressMetricViewedSub => 'Fragen geöffnet';

  @override
  String get progressMetricReviewed => 'GELERNT';

  @override
  String get progressMetricReviewedSub => 'Als gelernt markiert';

  @override
  String get progressMetricInProgress => 'IN ARBEIT';

  @override
  String get progressMetricInProgressSub => 'Auswahl getroffen';

  @override
  String get progressMetricAvailable => 'VERFÜGBAR';

  @override
  String get progressMetricAvailableSub => 'Fragen gesamt';

  @override
  String get progressAccuracyCardTitle => 'Verifizierte Trefferquote';

  @override
  String get progressAccuracyNoGraded =>
      'Noch keine ausgewerteten Übungs- oder Prüfungsantworten vorhanden';

  @override
  String get progressCorrectLabel => 'Richtig';

  @override
  String get progressIncorrectLabel => 'Falsch';

  @override
  String get progressAccuracyLabel => 'Genauigkeit';

  @override
  String get progressStreakLabel => 'Lernserie';

  @override
  String progressStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
      zero: '0 Tage',
    );
    return '$_temp0';
  }

  @override
  String get progressModuleBreakdownTitle => 'Fortschritt nach Kategorie';

  @override
  String get progressCategoryGw => 'Grundwissen';

  @override
  String get progressCategoryB => 'Personenkraftwagen';

  @override
  String get progressBookmarksLabel => 'Gemerkte Fragen';

  @override
  String progressBookmarksSaved(int count) {
    return '$count gespeichert';
  }

  @override
  String get progressTopicsCompletionTitle => 'Fortschritt nach Themen';

  @override
  String progressCompletedTopicsSummary(int completed, int total) {
    return '$completed von $total Themen abgeschlossen';
  }

  @override
  String get progressTopicCompletedBadge => 'Abgeschlossen';

  @override
  String get progressNoTopicsLive =>
      'Themenübersicht erscheint, sobald die Katalogfragen geladen sind.';

  @override
  String get progressLatestExamTitle => 'Letztes Prüfungsergebnis';

  @override
  String progressExamSummaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Prüfungen abgelegt',
      one: '1 Prüfung abgelegt',
      zero: 'Noch keine Prüfungen abgelegt',
    );
    return '$_temp0';
  }

  @override
  String get progressViewAllExams => 'Gesamter Prüfungsverlauf';

  @override
  String get progressNoExamsYet =>
      'Noch keine Vorprüfungen erfasst. Starten Sie eine Vorprüfung, um Ergebnisse zu sehen.';

  @override
  String get progressRecentActivityTitle => 'Letzte Übungsaktivität';

  @override
  String get progressEmptyRecentTitle => 'Keine aktuelle Übungsaktivität';

  @override
  String get progressEmptyRecentSubtitle =>
      'Fragen, die Sie im Lernbereich öffnen oder prüfen, erscheinen hier.';

  @override
  String get progressStatusCorrectBadge => 'Richtig';

  @override
  String get progressStatusIncorrectBadge => 'Falsch';

  @override
  String get progressDemoOverallStats => 'Gesamte Lernstatistik';

  @override
  String get progressDemoQuestionsStudied => 'GELERNT';

  @override
  String get progressDemoQuestionsAnswered => 'Beantwortete Fragen';

  @override
  String get progressDemoLevel => 'STUFE';

  @override
  String get progressDemoMilestoneRank => 'Lernrang';

  @override
  String get progressDemoReadyToBegin =>
      'Bereit zum Start? Üben Sie Fragen im Lernbereich, um Ihren Lernrang aufzubauen.';

  @override
  String get progressDemoPerTopic => 'Fortschritt pro Thema';

  @override
  String get progressDemoNoTopicAnalytics => 'Keine Themenanalysen verfügbar';

  @override
  String get progressChartTitle => 'Verteilung nach Fachstufe';

  @override
  String get progressChartSubtitle =>
      'Leitner-Verteilung über Lernfächer (Fach 0 – 3)';

  @override
  String get progressChartFootnote =>
      'Hinweis: Prozentwerte basieren auf lokalen Demo-Daten.';

  @override
  String get progressFach0Desc => 'Neu / nicht richtig';

  @override
  String get progressFach1Desc => '1x richtig';

  @override
  String get progressFach2Desc => '2x in Folge';

  @override
  String get progressFach3Desc => 'Prüfungsreif';

  @override
  String progressTopicAnswered(int answered, int total) {
    return 'Beantwortet: $answered / $total';
  }

  @override
  String progressTopicExamReady(int count) {
    return 'Prüfungsreif: $count';
  }

  @override
  String get profileTitle => 'Mein Profil';

  @override
  String get profileDemoModeBadge => 'Offline Demo Modus';

  @override
  String get profileCloudSyncedBadge => 'Aktiv · Synchronisiert';

  @override
  String get profileStatsTitle => 'Lernstatistik (Verifiziert)';

  @override
  String get profileStatsSubtitle =>
      'Ihre erfassten Lernfortschritte und Vorprüfungsergebnisse.';

  @override
  String get profileMetricViewed => 'Angesehen';

  @override
  String get profileMetricReviewed => 'Gelernt';

  @override
  String get profileMetricBookmarked => 'Markiert';

  @override
  String get profileMetricPreExams => 'Vorprüfungen';

  @override
  String profileMetricOfQuestions(int total) {
    return 'von $total Fragen';
  }

  @override
  String profileMetricGwBBreakdown(int gw, int b) {
    return 'GW: $gw | B: $b';
  }

  @override
  String get profileMetricSavedReview => 'Gemerkt für Wiederholung';

  @override
  String profileMetricBestScore(String percent) {
    return 'Bestwert: $percent%';
  }

  @override
  String get profileMetricNoExams => 'Noch keine Prüfung';

  @override
  String get profileSettingsSectionTitle => 'Einstellungen & Optionen';

  @override
  String get profileActionEditTitle => 'Profil bearbeiten';

  @override
  String get profileActionEditSubtitle => 'Name und Anzeigename anpassen';

  @override
  String get profileActionLangTitle => 'Prüfungssprache';

  @override
  String get profileActionSettingsTitle => 'App-Einstellungen';

  @override
  String get profileActionSettingsSubtitle =>
      'Sprache, App-Infos und Rechtliches';

  @override
  String get profileActionHelpTitle => 'Hilfe & Fahrschul-Support';

  @override
  String get profileActionHelpSubtitle => 'Prüfungsregeln und Support';

  @override
  String get profileActionAboutTitle => 'Über Powerdrive';

  @override
  String get profileActionAboutSubtitle => 'Version 1.0.0 (BMK Lehrplan)';

  @override
  String get profileActionPrivacyTitle => 'Datenschutzerklärung';

  @override
  String get profileActionPrivacySubtitle =>
      'DSGVO und Datenschutz bei Powerdrive';

  @override
  String get profileActionTermsTitle => 'Nutzungsbedingungen (AGB)';

  @override
  String get profileActionTermsSubtitle =>
      'Rechtliche Bedingungen für Fahrschüler';

  @override
  String get profileLogoutButton => 'Abmelden';

  @override
  String get profileLogoutDialogTitle => 'Abmelden';

  @override
  String get profileLogoutDialogMessage =>
      'Möchten Sie sich wirklich von Ihrem Powerdrive-Konto abmelden?';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get editProfileSectionTitle => 'Kontodaten anpassen';

  @override
  String get editProfileNameHint => 'z. B. Max Mustermann';

  @override
  String get editProfileNameRequired => 'Bitte geben Sie Ihren Namen ein.';

  @override
  String get editProfileNameTooShort =>
      'Der Name muss mindestens 2 Zeichen lang sein.';

  @override
  String get editProfileNameTooLong =>
      'Der Name darf maximal 50 Zeichen lang sein.';

  @override
  String get editProfileEmailHelper =>
      'E-Mail dient als feste Anmelde-Identität und kann hier nicht geändert werden.';

  @override
  String get editProfileSyncNotice =>
      'Änderungen werden automatisch in Ihrem Powerdrive-Profil gespeichert.';

  @override
  String get editProfileSaveButton => 'Änderungen speichern';

  @override
  String get editProfileSuccess => 'Profil erfolgreich aktualisiert.';

  @override
  String editProfileError(String error) {
    return 'Fehler beim Aktualisieren: $error';
  }

  @override
  String get settingsTitle => 'App-Einstellungen';

  @override
  String get settingsSectionLanguage => 'Sprache & Lokalisierung';

  @override
  String get settingsSectionAppInfo => 'App-Informationen';

  @override
  String get settingsDiagVersionLabel => 'App-Version';

  @override
  String get settingsDiagVersionValue => '1.0.0';

  @override
  String get settingsDiagCurriculumLabel => 'Führerschein-Lehrplan';

  @override
  String get settingsDiagCurriculumValue => 'Österreich BMK (Klassen GW & B)';

  @override
  String get settingsSectionInfoLegal => 'Informationen & Rechtliches';

  @override
  String get settingsPrivacyAdChoices => 'Datenschutz- & Werbeeinstellungen';

  @override
  String get settingsPrivacyAdChoicesSubtitle =>
      'DSGVO-Einwilligung für Werbung verwalten';

  @override
  String get settingsTermsShort => 'Nutzungsbedingungen';

  @override
  String get languageScreenTitle => 'Sprache / Language';

  @override
  String get languageSelectTitle => 'Prüfungssprache auswählen';

  @override
  String get languageSelectSubtitle =>
      'Wählen Sie Ihre bevorzugte Sprache für Übungsfragen und die Benutzeroberfläche.';

  @override
  String get languageGermanTitle => 'Deutsch';

  @override
  String get languageGermanBadge => 'Vollständig (100%)';

  @override
  String get languageGermanSubtitle =>
      'Offizieller österreichischer Führerschein-Prüfungsstoff (BMK)';

  @override
  String get languageEnglishTitle => 'English';

  @override
  String get languageEnglishBadge => 'Verifiziert + On-Device KI';

  @override
  String get languageEnglishSubtitle =>
      'Geprüftes Englisch (GW 1 & 2) + On-Device KI-Übersetzung für weitere Fragen';

  @override
  String get languageNoticeTitle => 'Wichtiger Hinweis zum Lehrplan';

  @override
  String get languageNoticeBody =>
      'Der offizielle Fragenkatalog des Bundesministeriums (BMK) ist in deutscher Originalfassung erstellt. Für GW-Themen 1 & 2 stehen verifizierte englische Übersetzungen bereit; weitere Fragen werden automatisch auf Ihrem Gerät übersetzt (Originaltext jederzeit einblendbar).';

  @override
  String get languageConfirmButton => 'Auswahl bestätigen';

  @override
  String languageChangedSnackbar(String language) {
    return 'Sprache auf $language eingestellt.';
  }

  @override
  String get helpTitle => 'Hilfe & Support';

  @override
  String get helpDeskTitle => 'Powerdrive Support-Desk';

  @override
  String get helpDeskSubtitle =>
      'Offizieller Fahrschul- & Technik-Kundendienst';

  @override
  String get helpContactEmailLabel => 'Support-E-Mail';

  @override
  String get helpContactDeveloperLabel => 'Entwickler';

  @override
  String get helpContactResponseLabel => 'Antwortzeit';

  @override
  String get helpContactResponseValue => '24 bis 48 Geschäftsstunden';

  @override
  String get helpExamRulesTitle => 'Prüfungsregeln in Österreich';

  @override
  String get helpExamRulesHeader => 'Ablauf der amtlichen PC-Prüfung';

  @override
  String get helpExamRulesBody =>
      '• Bestehensgrenze: Mindestens 80% der Gesamtpunkte pro Modul.\n• Zeitlimit: Maximal 30 bis 45 Minuten je Prüfungsabschnitt.\n• Multiple-Choice: Bis zu 4 Antworten pro Frage, 1 bis 4 können richtig sein.\n• Haupt- & Zusatzfragen: Falsche Hauptfragen schließen Folgefragen aus.';

  @override
  String get helpLinkPrivacy => 'Datenschutz';

  @override
  String get helpLinkTerms => 'Nutzungsbedingungen';

  @override
  String get aboutTitle => 'Über Powerdrive';

  @override
  String get aboutSubtitle =>
      'Offizielle österreichische Führerschein-Prüfungsvorbereitung';

  @override
  String get aboutVersionBadge => 'Version 1.0.0';

  @override
  String get aboutSyllabusTitle => 'Amtlicher Prüfungsstoff';

  @override
  String get aboutSyllabusBody =>
      'Der Fragenkatalog basiert auf den Richtlinien des Bundesministeriums für Klimaschutz, Umwelt, Energie, Mobilität, Innovation und Technologie (BMK) für die Führerscheinklassen Grundwissen (GW) und Personenkraftwagen (B).';

  @override
  String get aboutPublisherTitle => 'Herausgeber & Entwicklung';

  @override
  String get aboutCompanyLabel => 'Unternehmen';

  @override
  String get aboutContactLabel => 'Kontakt';

  @override
  String get aboutLinkPrivacy => 'Datenschutz';

  @override
  String get aboutLinkTerms => 'AGB';

  @override
  String get aboutLinkSupport => 'Support';

  @override
  String get legalPrivacyTitle => 'Datenschutzerklärung';

  @override
  String get legalTermsTitle => 'Nutzungsbedingungen (AGB)';

  @override
  String get legalPrivacyHeader => 'Datenschutz bei Powerdrive';

  @override
  String get legalTermsHeader => 'Allgemeine Geschäftsbedingungen';

  @override
  String get legalUpdatedDate =>
      'Stand: 24. November 2026 · Arshina IoT Solutions';

  @override
  String get legalPrivacySec1Title => '1. Verantwortlicher und Geltungsbereich';

  @override
  String get legalPrivacySec1Body =>
      'Diese Datenschutzerklärung gilt für die mobile App \"Powerdrive Learning\", betrieben von Arshina IoT Solutions.\n\nWir nehmen den Schutz Ihrer persönlichen Daten sehr ernst und verarbeiten Daten ausschließlich auf Grundlage der gesetzlichen Bestimmungen (DSGVO, DSG, TKG).';

  @override
  String get legalPrivacySec2Title =>
      '2. Erhobene Daten und Verarbeitungszwecke';

  @override
  String get legalPrivacySec2Body =>
      '• Benutzerkonto & Anmeldung:\nIhre E-Mail-Adresse und Anmeldedaten werden ausschließlich für eine sichere Anmeldung verwendet.\n\n• Lernfortschritt & Prüfungsergebnisse:\nIhre gelösten Übungsfragen, Merklisten und Vorprüfungsergebnisse werden gespeichert, um Ihren Lernfortschritt sitzungsübergreifend festzuhalten.\n\n• Werbung (Google AdMob):\nKostenlose Konten zeigen Banner- und Interstitial-Anzeigen über Google AdMob. Im EWR ist für personalisierte Werbung Ihre ausdrückliche DSGVO-Einwilligung erforderlich, die Sie jederzeit in den App-Einstellungen anpassen können.';

  @override
  String get legalPrivacySec3Title => '3. Datensicherheit';

  @override
  String get legalPrivacySec3Body =>
      'Die gesamte Kommunikation zwischen der App und unseren Servern erfolgt verschlüsselt nach modernen TLS/HTTPS-Sicherheitsstandards.';

  @override
  String get legalPrivacySec4Title => '4. Ihre Rechte (DSGVO)';

  @override
  String get legalPrivacySec4Body =>
      'Sie haben das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung der Verarbeitung sowie Datenübertragbarkeit. Wenn Sie Ihr Konto oder Ihre Daten löschen möchten, wenden Sie sich bitte an info@arishnaiotsolutions.com.';

  @override
  String get legalPrivacySec5Title => '5. Kontakt zum Datenschutz';

  @override
  String get legalPrivacySec5Body =>
      'Arshina IoT Solutions\nSupport-E-Mail: info@arishnaiotsolutions.com\nReaktionszeit: Innerhalb von 24 bis 48 Geschäftsstunden.';

  @override
  String get legalTermsSec1Title => '1. Geltungsbereich & Vertragsgegenstand';

  @override
  String get legalTermsSec1Body =>
      'Diese Nutzungsbedingungen regeln die Nutzung der Lernsoftware \"Powerdrive Learning\". Die App dient der theoretischen Vorbereitung auf die behördliche Führerscheinprüfung in Österreich (Klassen GW und B).';

  @override
  String get legalTermsSec2Title => '2. Nutzungsrecht & Urheberrecht';

  @override
  String get legalTermsSec2Body =>
      'Der offizielle Fragenkatalog und die Prüfungsfragen unterliegen den Vorgaben des österreichischen Bundesministeriums (BMK). Sämtliche Software-Komponenten, Benutzeroberflächen und Medieninhalte sind urheberrechtlich geschützt.';

  @override
  String get legalTermsSec3Title => '3. Benutzerkonto & Sorgfaltspflichten';

  @override
  String get legalTermsSec3Body =>
      'Der Nutzer ist verpflichtet, seine Zugangsdaten geheim zu halten und Dritten keinen unbefugten Zugriff auf sein Konto zu gewähren. Pro Fahrschüler ist ein individuelles Konto vorgesehen.';

  @override
  String get legalTermsSec4Title =>
      '4. Haftungsausschluss für Prüfungsergebnisse';

  @override
  String get legalTermsSec4Body =>
      'Powerdrive Learning bietet ein sorgfältig abgestimmtes Lern- und Prüfungssimulationssystem. Das Bestehen von Übungen oder Vorprüfungen in der App garantiert jedoch kein behördliches Bestehen der amtlichen Computerprüfung bei der zuständigen Behörde.';

  @override
  String get legalTermsSec5Title => '5. Änderungen & Kontakt';

  @override
  String get legalTermsSec5Body =>
      'Arshina IoT Solutions behält sich vor, diese Bedingungen bei technischen oder rechtlichen Weiterentwicklungen anzupassen. Anfragen richten Sie bitte an info@arishnaiotsolutions.com.';
}
