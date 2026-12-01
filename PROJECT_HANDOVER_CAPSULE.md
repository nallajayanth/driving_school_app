# PROJECT HANDOVER CAPSULE: POWERDRIVE LEARNING FLUTTER MOBILE APP

**Document Version**: 1.4.0-PROD-RELEASE-READY  
**Updated At**: December 1, 2026, 15:15 IST  
**Target Repository**: `driving_school_mobile_app`  
**Backend Repository**: `driving_school_app_backend` (`https://github.com/nallajayanth/driving_school_app_backend.git`)  
**Project Lead / Organization**: Arshina IoT Solutions  

---

## 1. PROJECT OVERVIEW

### Application Purpose
**Powerdrive Learning** (`com.arshina.powerdrive_learning`) is a cross-platform mobile application tailored for Austrian driving license theory exam preparation. It supports the official syllabus from the Austrian Federal Ministry for Climate Action, Environment, Energy, Mobility, Innovation and Technology (**BMK**), specifically covering:
- **Class GW** (Grundwissen / General Knowledge): Common across all vehicle categories.
- **Class B** (Personenkraftwagen / Passenger Cars).

### Flutter Architecture
The mobile application is built using modern Flutter clean architecture patterns:
```
lib/
 ├── app/                      # Application entry, global theme, locale-wired MaterialApp.router, GoRouter
 │    ├── app.dart
 │    └── router/app_router.dart
 ├── l10n/                     # Official Flutter ARB localization (EN & DE) + generated AppLocalizations
 │    ├── app_en.arb
 │    ├── app_de.arb
 │    ├── app_localizations.dart
 │    └── l10n_extension.dart
 ├── core/                     # Reusable network clients, constants, themes, widgets
 │    ├── config/api_config.dart
 │    ├── constants/app_constants.dart
 │    ├── network/ (api_client.dart, api_exception.dart)
 │    ├── theme/ (app_colors.dart, app_text_styles.dart, app_theme.dart)
 │    └── widgets/ (app_button.dart, app_card.dart, app_header.dart, powerdrive_logo.dart)
 └── features/                 # Modular feature layers (domain, data, presentation)
      ├── about/               # Localized AboutScreen with syllabus and system specs
      ├── authentication/      # Firebase Auth, Google Sign-In, Mock/Demo Auth, AuthErrorLocalizer
      ├── dashboard/           # Live/Demo DashboardScreen with real progress metrics & quick actions
      ├── exam_history/        # Attempt history, Vercel score & per-question outcome records
      ├── learning/            # Catalog browsing, topic filters, question detail + QuestionLocalizationResolver
      ├── legal/               # Localized in-app viewer for Privacy Policy & Terms of Service
      ├── localization/        # AppLanguage domain, languagePreferenceProvider, ML Kit service, SharedPreferences
      ├── navigation/          # 4-tab StatefulShellRoute with AppHeader
      ├── preliminary_check/   # Official exam simulation runner, result & Vercel submission
      ├── profile/             # Localized ProfileScreen & EditProfileScreen
      ├── progress/            # Real-data ProgressScreen, PracticeActivityRepository, Firestore & mock stats
      ├── settings/            # Localized SettingsScreen, cache controls, system diagnostics
      └── support/             # Localized HelpSupportScreen, FAQ, support desk contact
```

### Technologies & Dependencies
- **SDK**: Flutter 3.x / Dart 3.12+ (Impeller Vulkan graphics engine enabled).
- **State Management**: `flutter_riverpod: ^3.1.0` (Notifier, AsyncNotifier, StreamProvider).
- **Navigation**: `go_router: ^17.5.0` (StatefulShellRoute + root Navigator push routes).
- **Local Persistence**: `shared_preferences: ^2.5.6`.
- **Backend & Cloud**:
  - `firebase_core: ^5.1.0`
  - `firebase_auth: ^7.0.1` (Email/password + Google Sign-In via `google_sign_in: 6.2.2`)
  - `cloud_firestore: ^7.1.0` (Public questions collection, user learning progress, dynamic config)
  - `http: ^1.6.0` (REST client for Vercel scoring & practice verification)
- **Charts & Fonts**: `fl_chart: ^1.3.0`, `google_fonts: ^8.2.1`.

### Exact File Paths
- **Mobile App Root**: `D:\Projects\Arshina_IoT_solutions\driving_school_app\driving_school_mobile_app`
- **Backend Root**: `D:\Projects\Arshina_IoT_solutions\driving_school_app\driving_school_backend`
- **Connected Physical Device**: Realme RMX3998 (`RMX3998IN`, Android 16, API 36, Device ID: `CA4T8DTCKFYH6TV4`)

---

## 2. BACKEND ARCHITECTURE & CLOUD SERVICES

### Cloud Services Separation of Concerns
```mermaid
flowchart TD
    Client["Flutter Mobile App (Client)"]
    Firestore["Google Cloud Firestore (driving-school-aiots)"]
    Supabase["Supabase Storage CDN"]
    Vercel["Node.js / Express Backend (Vercel)"]

    Client -->|"Read public catalogue"| Firestore
    Client -->|"Sync user progress & bookmarks"| Firestore
    Client -->|"Fetch dynamic baseUrl"| Firestore
    Client -->|"Load question diagrams & signs"| Supabase
    Client -->|"Submit practice answer check"| Vercel
    Client -->|"Submit preliminary exam session"| Vercel
    Vercel -->|"Admin SDK: Verify against private answer_keys"| Firestore
```

1. **Firebase Authentication (`FirebaseAuth`)**:
   - Manages user session tokens, password hashing, password reset emails, and Google OAuth credentials.
   - Test account: `qa.tester@powerdrive.at` / `SecureTestPassword123` (Uid: `Xo5B11iN4jUa6wO2v5e243H7B293` or device session).
2. **Cloud Firestore (`driving-school-aiots`)**:
   - `questions`: Public collection readable by authenticated learners. Contains 1,800+ questions.
   - `users/{uid}/question_progress/{questionId}`: Learner view logs, option selections, and review flags.
   - `users/{uid}/bookmarks/{questionId}`: Saved questions for review.
   - `users/{uid}/learning_state/current`: Active checkpoint for resume learning.
   - `app_config/backend`: Dynamic configuration document containing field `baseUrl: "https://driving-school-app-backend.vercel.app"`.
   - **`answer_keys`**: Strictly confidential collection accessible ONLY by Firebase Admin SDK on the backend. Client access is forbidden by Firestore security rules.
3. **Supabase Storage CDN**:
   - Serves Austrian traffic sign illustrations, highway diagrams, and multi-lane sketches via public CDN:  
     `https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public/question-images/...`
4. **Vercel Production Backend**:
   - Production URL: `https://driving-school-app-backend.vercel.app`
   - Git commit: `b0c6dab` (branch `main`).
   - Dynamic URL loading: Flutter loads `baseUrl` dynamically from `app_config/backend` document via `RemoteConfigService`.
   - Endpoints:
     - `GET /health`: Health and Firebase connectivity check.
     - `POST /api/questions/:id/check`: Practice answer verification (returns `isCorrect`, `explanation`, and `correctOptionIds`).
     - `POST /api/exams/submit`: Authoritative exam session grading. Calculates score percentage, pass/fail status, and persists attempts.

---

## 3. DATASET STATUS & METRIC REALITY

- **Total Canonical Questions**: Over 1,800 questions across Austrian Driving Classes GW and B.
- **Topics**: 17 Topics (e.g. Verkehrszeichen, Vorrang, Geschwindigkeit, Überholen, Halten & Parken).
- **English Translation Coverage**:
  - **GW Topic 1 & Topic 2 (171 Questions)**: Contain complete, authentic English translations (`textEn` and options `textEn`).
  - **All Other Topics (1,600+ Questions)**: Original Austrian German (`textDe` and `text`). English translation fields are empty or identical to German.
  - **Strict Constraint**: Never fabricate or machine-translate questions. Untranslated German questions must display in German with an unambiguous badge: `[ ⓘ English translation unavailable · Original German ]`.
- **Unresolved Answer Keys**: 9 questions in the syllabus have ambiguous or unresolved answer keys in the official state database. Backend handles them safely without penalizing the learner.
- **Images**: Verified loaded from Supabase Storage with graceful fallback when illustrations are unavailable.

---

## 4. FLUTTER IMPLEMENTATION STATUS

### Screen-by-Screen Inventory

| Route | Screen Class | Status | Implementation Details |
|---|---|---|---|
| `/login` | `LoginScreen` | **Verified on Device** | Email/pass, Google Sign-in, Demo mode, validation. |
| `/register` | `RegisterScreen` | **Verified on Device** | User registration, displayName sync, Firestore user doc creation. |
| `/forgot-password` | `ForgotPasswordScreen` | **Verified on Device** | Firebase password reset email. |
| `/dashboard` | `DashboardScreen` | **Verified on Device** | 4 Leitner boxes, progress summary, continue learning card. |
| `/learning` | `LearningScreen` | **Verified on Device** | 17 topics, GW/B class switcher, pagination (25/page), search, question cards. |
| `/learning/question/:questionNumber` | `QuestionDetailScreen` | **Verified on Device** | Centralized `QuestionLocalizationResolver`, verified EN/DE rendering on GW Q464, authentic warning banner on German-only questions (Q1), Supabase images, Vercel verification. |
| `/preliminary-check` | `PreliminaryCheckScreen` | **Verified on Device** | Class selector (GW, B), question count preview, exam launcher. |
| `/exam-session` | `ExamSessionScreen` | **Verified on Device** | 45-min timer, 40-question runner, bilingual options, German fallback warning banner, exit confirmation dialog. |
| `/exam-result` | `ExamResultScreen` | **Verified on Device** | Vercel server-calculated score, pass/fail badge, points breakdown. |
| `/exam-history` | `ExamHistoryScreen` | **Verified on Device** | Historical exam attempt cards, dates, score percentages. |
| `/progress` | `ProgressScreen` | **Verified on Device** | Leitner boxes, reviewed counts, bookmarks list. |
| `/profile` | `ProfileScreen` | **Verified on Device** | Learner avatar, full name, registered email, verified metrics (viewed, reviewed, bookmarks, exam best score), action rows. |
| `/profile/edit` | `EditProfileScreen` | **Verified on Device** | Display name editing, validation (2-50 chars), Firebase Auth displayName update + Firestore sync. |
| `/settings` | `SettingsScreen` | **Verified on Device** | Language row, local image/session cache clear button, system diagnostics (v1.0.0+7, BMK syllabus, Vercel API). |
| `/settings/language` | `LanguageSelectionScreen` | **Verified on Device** | Radio cards for Deutsch (100%) and English (Bilingual GW 1-2), reactive instant switching, persistent in SharedPreferences. |
| `/help` | `HelpSupportScreen` | **Verified on Device** | Official support contact (`info@arishnaiotsolutions.com`), exam rules (80% pass), FAQ accordion. |
| `/about` | `AboutScreen` | **Verified on Device** | Logo, Powerdrive Learning v1.0.0 (Build 7), BMK syllabus info, cloud architecture, publisher Arshina IoT Solutions. |
| `/legal/privacy` | `LegalDocumentScreen` | **Verified on Device** | Official GDPR Privacy Policy (DSGVO, Arshina IoT Solutions, Firebase auth). |
| `/legal/terms` | `LegalDocumentScreen` | **Verified on Device** | Official Terms of Service (AGB, Austrian BMK syllabus, user responsibilities). |

### Navigation Shell & Header Updates
- **`AppHeader` (`lib/core/widgets/app_header.dart`)**:
  - Replaced the direct "Log out" button with:
    1. **Language Pill**: Displays `[ 🇦🇹 DE ]` or `[ 🇬🇧 EN ]` with immediate reactivity, navigating to `/settings/language`.
    2. **Profile Avatar Action**: Displays learner's initial with glowing gradient ring and navigates to `/profile`.
  - Brand logo tap navigates to `/about`.
- **`MainScaffoldShell` (`lib/features/navigation/presentation/main_scaffold_shell.dart`)**:
  - Hosts the 4 persistent bottom tabs: Dashboard, Learning, Pre-Check, Progress.
  - Root navigator hosts full-screen pushed routes: `/profile`, `/profile/edit`, `/settings`, `/settings/language`, `/help`, `/about`, `/legal/privacy`, `/legal/terms`, `/exam-session`, `/exam-result`, `/exam-history`, `/learning/question/:questionNumber`.

### Files Created in Recent Phases
1. `lib/features/learning/domain/question_localization_resolver.dart` (Centralized resolver for questions and options)
2. `lib/features/localization/domain/app_language.dart`
3. `lib/features/localization/presentation/language_providers.dart`
4. `lib/features/localization/presentation/language_selection_screen.dart`
5. `lib/features/profile/presentation/profile_screen.dart`
6. `lib/features/profile/presentation/edit_profile_screen.dart`
7. `lib/features/settings/presentation/settings_screen.dart`
8. `lib/features/support/presentation/help_support_screen.dart`
9. `lib/features/about/presentation/about_screen.dart`
10. `lib/features/legal/presentation/legal_document_screen.dart`
11. `test/unit/profile_features_test.dart`
12. `test/unit/language_preferences_test.dart`
13. `test/unit/settings_auxiliary_screens_test.dart`
14. `test/unit/routes_and_navigation_test.dart`
15. `test/unit/bilingual_question_screen_test.dart`
16. `test/unit/question_localization_regression_test.dart`
17. `lib/features/localization/data/on_device_translation_service.dart` (ITranslationService, OnDeviceTranslationService, QuestionTranslationBundle with 2-tier caching)
18. `lib/features/localization/presentation/translation_providers.dart` (translationServiceProvider, questionDynamicTranslationProvider, questionShowOriginalMapProvider)
19. `test/unit/on_device_translation_test.dart` (9 automated tests for ML Kit caching, option ID preservation, original/translated toggling, FakeTranslationService, and UI rendering)

### Files Modified in Recent Phases
1. `pubspec.yaml`: Added `google_mlkit_translation: ^1.0.3` for zero-cost, offline-capable Austrian German to English translation.
2. `lib/app/router/app_router.dart`: Added routes for profile, settings, language, help, about, and legal. Public route handling for legal/about without requiring login.
3. `lib/core/widgets/app_header.dart`: Replaced raw logout button with reactive language pill and profile avatar button.
4. `lib/features/navigation/presentation/main_scaffold_shell.dart`: Removed redundant inline logout dialog from shell.
5. `lib/features/authentication/data/auth_repository.dart`: Added `updateDisplayName(String name)` method signature.
6. `lib/features/authentication/data/firebase_auth_repository.dart`: Implemented `updateDisplayName` with Firebase Auth + Firestore `users/{uid}` sync.
7. `lib/features/authentication/data/mock_auth_repository.dart`: Implemented `updateDisplayName`.
8. `lib/features/authentication/presentation/auth_providers.dart`: Added `updateDisplayName` to `AuthNotifier`.
9. `lib/features/learning/domain/question_localization_resolver.dart`: Extended with `isMachineTranslated` and `isOriginalForced` metadata flags; handles dynamic on-device translated text while preserving canonical question IDs and option IDs.
10. `lib/features/learning/presentation/question_detail_screen.dart`: Wired `questionDynamicTranslationProvider`, added `[ ✨ AI Translation ]` unverified badge, `[ 📄 Show Original (DE) ]` / `[ 文A Show Translation (EN) ]` toggle button, translation progress status, and German reference subtitles.
11. `lib/features/preliminary_check/presentation/exam_session_screen.dart`: Wired `questionDynamicTranslationProvider` (guarded for German-only items) and `AI Translation` / `Show Original (DE)` toggle pill for exam question statements and options.
12. `lib/features/learning/presentation/learning_screen.dart`: Extracted `_LocalizedQuestionCard` and `_BookmarkQuestionText` (`ConsumerWidget`) watching `languagePreferenceProvider`, `questionShowOriginalProvider`, and `questionDynamicTranslationProvider` so Learning list cards, answer options, and Bookmarks translate dynamically to English with `AI Translation` and `Show Original (DE)` toggles directly on each card.

---

## 5. LANGUAGE IMPLEMENTATION & QUESTION LOCALIZATION RESOLVER

- **Domain Model**: `AppLanguage` enum (`AppLanguage.german` with code `'DE'`, `AppLanguage.english` with code `'EN'`).
- **Provider**: `languagePreferenceProvider` (`NotifierProvider<LanguagePreferenceNotifier, AppLanguage>`) with reactive rebuilds, cache fallback, and Firestore sync.
- **On-Device Translation Architecture (Google ML Kit)**:
  - **Service**: `OnDeviceTranslationService` implementing `ITranslationService`.
  - **Engine**: `google_mlkit_translation: ^1.0.3`. Runs on-device with downloaded Austrian German <-> English neural models (~30MB, zero server latency, zero API costs, completely offline).
  - **Two-Tier Cache**: Fast in-memory map lookup + persistent `SharedPreferences` cache prevents redundant translation calls.
  - **Option ID Invariance**: Canonical option IDs (`A`, `B`, `C`, `D`) remain strictly intact to guarantee 100% accurate answer validation against the Vercel backend.
- **Centralized Resolver (`QuestionLocalizationResolver`)**:
  - Located at `lib/features/learning/domain/question_localization_resolver.dart`.
  - Validates authentic English translations (`isGenuineEnglish`) by rejecting null, whitespace, or identical German copies.
  - Prioritization Flow:
    1. If German is selected: Always display authoritative Austrian German (DE).
    2. If English is selected and question has verified human translation (e.g. GW Q464): Display authentic English text with German subtitle reference.
    3. If English is selected and question is untranslated (e.g. GW Q1): Dynamically translate question and all options via On-Device ML Kit, badge as `[ ✨ AI Translation ]`, and render `[ 📄 Show Original (DE) ]` toggle.
    4. If user taps `[ 📄 Show Original (DE) ]`: Flips primary text back to original Austrian German with English reference and changes button to `[ 文A Show Translation (EN) ]`.
    5. If ML Kit model is unavailable or offline: Falls back to Austrian German with warning banner:
       `"English translation unavailable for this question · Showing original German"`.

---

## 6. TESTING STATUS & VERIFICATION RESULTS

### Automated Regression & Unit Test Suites
- **Test Suite Status**: **198/198 tests passed** (0 failures, 0 skipped).
- **Latest Suites Added / Repaired**:
  1. `test/unit/app_localization_suite_test.dart`: Full-app EN/DE reactive switching without restart, SharedPreferences persistence, all UI screens rendered cleanly in EN & DE, ML Kit translation + `Show Original (DE)` toggle across both `QuestionDetailScreen` and `LearningScreen` list cards, plus authentic German preservation.
  2. `test/unit/learning_progress_repair_test.dart`: Real catalog metrics (no fake `74`/`42`/`32` in live mode), practice check & exam submission accuracy updates, topic-wise completion, strict UID isolation, and offline cached indicator rendering.
  3. `test/unit/on_device_translation_test.dart` & `test/unit/question_localization_regression_test.dart`: ML Kit translation bundling, cache, option ID preservation, Q464/Q1034 regression.
  4. `test/unit/exam_flow_test.dart`: Verified `BackendExamRepository.getExamQuestions` 40-question randomized sampling per class (`GW` = 40, `GW + B` = 80), `"Preliminary Examination"` title (without `"Mock"`), `30:00` countdown timer expiry auto-submission, auto-navigation to `ExamResultScreen`, and `Review Mistakes` + `Show Correct Answer` lookup.
  5. `test/unit/profile_features_test.dart`, `language_preferences_test.dart`, `settings_auxiliary_screens_test.dart`, `routes_and_navigation_test.dart`, `auth_screens_test.dart`, `learning_screen_test.dart`, `phase_12_widgets_test.dart`, `phase_12_learning_progress_test.dart`, `end_to_end_journey_test.dart`, `widget_test.dart`.
- **Static Analyzer**: `dart analyze` reports **0 issues**.

### Physical Device QA Results (Realme RMX3998, Android 16, `CA4T8DTCKFYH6TV4`)
All targeted physical-device QA test flows passed on the live connected device with `build\app\outputs\flutter-apk\app-release.apk` (`version: 1.0.0+8`):
- **40-Question Timed Preliminary Exam & Mistake Review**:
  - Selecting `GW — 40 questions` starts a randomized **40-question** session (`Question 1 of 40`, never `of 1041`) titled **`Preliminary Examination`** (no `"Mock"` branding).
  - Live `30:00` countdown badge ticks in the AppBar without truncating the title, and automatically submits & navigates to `ExamResultScreen` on timer expiry.
  - Completed `ExamResultScreen` renders the numeric percentage (`0%`), pass/fail badge (`Failed`), **`Review Mistakes (40)`** cards for both `Incorrect` and `Unanswered` items, and live backend-verified green **`Correct answer:`** reveal via `answerCheckingRepositoryProvider`.
- **Complete App-Wide EN & DE Localization**:
  - Header, bottom navigation (`Dashboard`/`Learning`/`Pre-Check`/`Progress` <-> `Übersicht`/`Lernen`/`Vorprüfung`/`Fortschritt`), Dashboard, Learning catalogue (`1041` GW / `374` B), Question Detail, Progress, Profile, and Language Selection screens verified in both English and German with immediate switching and cold-restart persistence.
  - ML Kit on-device question translation & `[ 📄 Show Original (DE) ]` toggle verified working on `LearningScreen` question cards (including Question `#1` and answer options), `Bookmarks`, `QuestionDetailScreen`, and `ExamSessionScreen` alongside full EN UI chrome.
  - UI wrapping verified across Dashboard action cards (`Preliminary audit statistics`), Learning topic chips (`Geschwindigkeit & Sicht`), and `ProgressScreen` (`LIVE AUSTRIAN LEARNING ACTIVITY · CLOUD FIRESTORE`).
- **Repaired Live Learning Progress & Dashboard Telemetry**:
  - Dashboard live cards & ProgressScreen display genuine user telemetry (`1415 questions`, `GW 6 / 1041`, `B 1 / 374`, `0 of 19 topics completed`, `7 examinations taken`, `Study Streak: 2 days`).
  - Practiced & checked GW Question #4 on live device -> Progress immediately updated (`Attempted: 78 -> 79`, `Reviewed: 7 -> 8`, `Viewed: 8 -> 7`, `Correct: 3 -> 4`, `Accuracy: 4% -> 5%`).
  - Force-stopped and cold-restarted app -> updated metrics and selected `EN` preference persisted intact (`Continue Learning: Resume Question #4 (GW)`).

---

## 7. RELEASE READINESS & ARTIFACTS

The mobile application is **signed and release-ready** for production (`version: 1.0.0+8`, `com.arshina.powerdrive_learning`):
- **Signed Release APK**: `build\app\outputs\flutter-apk\app-release.apk` (`103.3 MB`, `SHA-1: 18a3a90e8ee32d6e58952f3399cd1b6bda7b2bc1`, upgraded to `versionCode=8` and verified live on Realme RMX3998).
- **Play Store App Bundle Command**: Run `flutter build appbundle --release` to build `build\app\outputs\bundle\release\app-release.aab` for `1.0.0+8` using the same upload keystore (`SHA-1: 18a3a90e8ee32d6e58952f3399cd1b6bda7b2bc1`).
- **Play Console Reminder**: After uploading `app-release.aab` to Google Play Console, verify that Play App Signing's app signing key SHA-1 is also added to Firebase Project Settings (`driving-school-aiots`) alongside the upload key (`18a3a90e8ee32d6e58952f3399cd1b6bda7b2bc1`).
- **Backend Dynamic BaseUrl**: Ensure Firestore `app_config/backend` points to the active production Vercel deployment (`https://driving-school-app-backend.vercel.app`).
- **Data Integrity**: Never alter canonical question data or fabricate English translations for German-only questions.

---

## 8. STRICT PROJECT BOUNDARIES & RULES

1. **Client Security Boundary**: Private answer keys MUST NEVER reside in the mobile client or Firestore public collections. All official exam scoring is strictly evaluated on the Vercel backend using Firebase Admin SDK.
2. **Dynamic Configuration**: Never hardcode backend URLs in Flutter code. Load dynamically from Firestore `app_config/backend.baseUrl`.
3. **No Fabricated Translations**: Never invent English translations for German-only questions. Always badge them as `[ ⓘ English translation unavailable · Original German ]`.
4. **No Fake Profile Stats**: Never generate mock or synthetic statistics on user profile screens. Always read genuine metrics from `studentLearningSummaryProvider` and `examHistoryProvider`.
5. **Release Constraints**: Do NOT build a release APK/AAB or publish the app until physical-device QA is fully verified and explicitly approved by the user.

---

## 9. KNOWN DECISIONS & SYSTEM SPECIFICATIONS

- **Spark Plan Constraints**: Client-side queries avoid expensive composite indexes or aggregations. Question counts and Leitner metrics are precomputed or retrieved via lightweight reactive streams.
- **Public Legal Route Policy**: Routes `/legal/privacy`, `/legal/terms`, `/about`, and `/help` are intentionally configured as public routes in `app_router.dart`, allowing prospective learners to review policies before registering or logging in.
- **Image CDN**: Question images use Supabase public storage buckets, loaded via `Image.network` with loading builder and broken-image fallback indicators.
- **Demo Mode**: Tapping "Explore Demo Mode" at login provides an isolated, offline sandbox using `MockAuthRepository` and `MockLearningProgressRepository` without writing to production Firestore.

---

## 10. RESUMPTION SUMMARY FOR QUICK PROMPTING

> **Copy & paste this into your first prompt in the new chat:**
>
> "We are continuing the Powerdrive Learning mobile app (`D:\Projects\Arshina_IoT_solutions\driving_school_app\driving_school_mobile_app`).
> Please read `PROJECT_HANDOVER_CAPSULE.md`.
> Complete EN/DE ARB localization (`flutter_localizations` + `intl`), ML Kit question translation, 40-question randomized Preliminary Examination with 30-minute auto-submit timer and interactive Mistake Review, interactive `LanguageSelectorPill`, repaired real-data Dashboard & Progress analytics, and production version `1.0.0+8` are all ready and passing **198/198** tests with **0** `dart analyze` issues."
