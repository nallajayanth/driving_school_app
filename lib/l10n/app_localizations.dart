import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Powerdrive Learning'**
  String get appTitle;

  /// No description provided for @appShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Powerdrive'**
  String get appShortTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Austrian Driver Training Platform'**
  String get appTagline;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get navLearning;

  /// No description provided for @navPreCheck.
  ///
  /// In en, this message translates to:
  /// **'Pre-Check'**
  String get navPreCheck;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @backTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// No description provided for @switchLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguageTooltip;

  /// No description provided for @myProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfileTooltip;

  /// No description provided for @aboutPowerdriveTooltip.
  ///
  /// In en, this message translates to:
  /// **'About Powerdrive'**
  String get aboutPowerdriveTooltip;

  /// No description provided for @editProfileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTooltip;

  /// No description provided for @bookmarkQuestionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bookmark question'**
  String get bookmarkQuestionTooltip;

  /// No description provided for @removeBookmarkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmarkTooltip;

  /// No description provided for @exitExamTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit exam'**
  String get exitExamTooltip;

  /// No description provided for @closeResultTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close result'**
  String get closeResultTooltip;

  /// No description provided for @clearFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear topic filter'**
  String get clearFilterTooltip;

  /// No description provided for @togglePasswordVisibilityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle password visibility'**
  String get togglePasswordVisibilityTooltip;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @commonPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get commonPrevious;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get commonFinish;

  /// No description provided for @commonResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get commonResume;

  /// No description provided for @commonStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get commonStudent;

  /// No description provided for @commonNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get commonNotSet;

  /// No description provided for @commonQuestionsUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{question} other{questions}}'**
  String commonQuestionsUnit(int count);

  /// No description provided for @commonPointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Points'**
  String commonPointsCount(int count);

  /// No description provided for @authLoginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLoginWelcome;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your Austrian driving theory training'**
  String get authLoginSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get authEmailHint;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get authPasswordRequired;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOrDivider;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authRegisterNow.
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get authRegisterNow;

  /// No description provided for @authExploreDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Explore Demo Mode (Offline)'**
  String get authExploreDemoMode;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start preparing for your Austrian driving licence exam'**
  String get authRegisterSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Max Mustermann'**
  String get authFullNameHint;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get authNameRequired;

  /// No description provided for @authPasswordMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (min. 6 characters)'**
  String get authPasswordMinLabel;

  /// No description provided for @authPasswordMinError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authPasswordMinError;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordsMismatch;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInLink;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotTitle;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address and we will send you a password reset link.'**
  String get authForgotSubtitle;

  /// No description provided for @authResetEmailSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Reset Email Sent'**
  String get authResetEmailSentTitle;

  /// No description provided for @authResetEmailSentBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your inbox at {email} and follow the instructions to reset your password.'**
  String authResetEmailSentBody(String email);

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get authBackToSignIn;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendResetLink;

  /// No description provided for @authErrInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please check your credentials.'**
  String get authErrInvalidCredentials;

  /// No description provided for @authErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email address.'**
  String get authErrEmailInUse;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak. Please use at least 6 characters.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This user account has been disabled. Please contact support.'**
  String get authErrUserDisabled;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network connection error. Please check your internet connection.'**
  String get authErrNetwork;

  /// No description provided for @authErrGoogleCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get authErrGoogleCancelled;

  /// No description provided for @authErrGoogleConfig.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in configuration error. Please verify app signing configuration.'**
  String get authErrGoogleConfig;

  /// No description provided for @authErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'An unexpected authentication error occurred. Please try again.'**
  String get authErrGeneric;

  /// No description provided for @dashboardLiveBanner.
  ///
  /// In en, this message translates to:
  /// **'Official Austrian Platform · Active'**
  String get dashboardLiveBanner;

  /// No description provided for @dashboardDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'Development Mode · Local Mock Data'**
  String get dashboardDemoBanner;

  /// No description provided for @dashboardWelcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {userName}!'**
  String dashboardWelcomeUser(String userName);

  /// No description provided for @dashboardRoleCandidate.
  ///
  /// In en, this message translates to:
  /// **'Theory Candidate'**
  String get dashboardRoleCandidate;

  /// No description provided for @dashboardIntroText.
  ///
  /// In en, this message translates to:
  /// **'It\'s great to have you here! Choose how you would like to continue:'**
  String get dashboardIntroText;

  /// No description provided for @dashboardContinueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get dashboardContinueLearning;

  /// No description provided for @dashboardResumeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Resume Question #{number} ({module})'**
  String dashboardResumeQuestion(int number, String module);

  /// No description provided for @dashboardActionPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice exam questions'**
  String get dashboardActionPracticeTitle;

  /// No description provided for @dashboardActionPracticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Study Official GW & Class B theory modules'**
  String get dashboardActionPracticeSubtitle;

  /// No description provided for @dashboardActionPreCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Start preliminary check'**
  String get dashboardActionPreCheckTitle;

  /// No description provided for @dashboardActionPreCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Timed 30-minute exam with instant results'**
  String get dashboardActionPreCheckSubtitle;

  /// No description provided for @dashboardActionStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Preliminary audit statistics'**
  String get dashboardActionStatsTitle;

  /// No description provided for @dashboardActionStatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review past attempts, scores & readiness'**
  String get dashboardActionStatsSubtitle;

  /// No description provided for @dashboardProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning progress'**
  String get dashboardProgressTitle;

  /// No description provided for @dashboardProgressViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View full analytics'**
  String get dashboardProgressViewDetails;

  /// No description provided for @dashboardBox0Title.
  ///
  /// In en, this message translates to:
  /// **'Box 0'**
  String get dashboardBox0Title;

  /// No description provided for @dashboardBox0Label.
  ///
  /// In en, this message translates to:
  /// **'New or not correct'**
  String get dashboardBox0Label;

  /// No description provided for @dashboardSubject1Title.
  ///
  /// In en, this message translates to:
  /// **'Subject 1'**
  String get dashboardSubject1Title;

  /// No description provided for @dashboardSubject1Label.
  ///
  /// In en, this message translates to:
  /// **'1x correct'**
  String get dashboardSubject1Label;

  /// No description provided for @dashboardSubject2Title.
  ///
  /// In en, this message translates to:
  /// **'Subject 2'**
  String get dashboardSubject2Title;

  /// No description provided for @dashboardSubject2Label.
  ///
  /// In en, this message translates to:
  /// **'Correct twice in a row'**
  String get dashboardSubject2Label;

  /// No description provided for @dashboardSubject3Title.
  ///
  /// In en, this message translates to:
  /// **'Subject 3'**
  String get dashboardSubject3Title;

  /// No description provided for @dashboardSubject3Label.
  ///
  /// In en, this message translates to:
  /// **'Ready for the exam'**
  String get dashboardSubject3Label;

  /// No description provided for @dashboardTipLabel.
  ///
  /// In en, this message translates to:
  /// **'STUDY TIP'**
  String get dashboardTipLabel;

  /// No description provided for @dashboardTipText.
  ///
  /// In en, this message translates to:
  /// **'Tip: You can switch to the pre-test at any time to test your progress!'**
  String get dashboardTipText;

  /// No description provided for @dashboardErrorLoadProgress.
  ///
  /// In en, this message translates to:
  /// **'Failed to load learning progress'**
  String get dashboardErrorLoadProgress;

  /// No description provided for @learningLiveBanner.
  ///
  /// In en, this message translates to:
  /// **'Official Austrian Catalogue · Active'**
  String get learningLiveBanner;

  /// No description provided for @learningDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'Development Mode · Local Mock Data'**
  String get learningDemoBanner;

  /// No description provided for @learningHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning units at a glance'**
  String get learningHeaderTitle;

  /// No description provided for @learningQuestionNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Question number:'**
  String get learningQuestionNumberLabel;

  /// No description provided for @learningSearchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1278'**
  String get learningSearchHint;

  /// No description provided for @learningCallButton.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get learningCallButton;

  /// No description provided for @learningEnterQuestionNumberError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a question number'**
  String get learningEnterQuestionNumberError;

  /// No description provided for @learningValidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid numeric number (e.g. 1278)'**
  String get learningValidNumberError;

  /// No description provided for @learningQuestionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Question #{number} was not found in the catalog.'**
  String learningQuestionNotFound(int number);

  /// No description provided for @learningFailedToLoadClasses.
  ///
  /// In en, this message translates to:
  /// **'Failed to load classes: {error}'**
  String learningFailedToLoadClasses(String error);

  /// No description provided for @learningClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Class {code}'**
  String learningClassLabel(String code);

  /// No description provided for @learningClassGwDesc.
  ///
  /// In en, this message translates to:
  /// **'Austrian General Driving Knowledge (Grundwissen)'**
  String get learningClassGwDesc;

  /// No description provided for @learningClassBDesc.
  ///
  /// In en, this message translates to:
  /// **'Austrian Class B Passenger Car Theory'**
  String get learningClassBDesc;

  /// No description provided for @learningContinueBannerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question #{number} ({module})'**
  String learningContinueBannerQuestion(int number, String module);

  /// No description provided for @learningTabQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions ({count})'**
  String learningTabQuestions(int count);

  /// No description provided for @learningTabTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics ({count})'**
  String learningTabTopics(int count);

  /// No description provided for @learningTabBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks ({count})'**
  String learningTabBookmarks(int count);

  /// No description provided for @learningNoUnitsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No learning units available for this class'**
  String get learningNoUnitsAvailable;

  /// No description provided for @learningFailedLoadBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Failed to load bookmarks'**
  String get learningFailedLoadBookmarks;

  /// No description provided for @learningNoBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked questions yet'**
  String get learningNoBookmarksTitle;

  /// No description provided for @learningNoBookmarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any question in GW or Category B to save it for quick review.'**
  String get learningNoBookmarksSubtitle;

  /// No description provided for @learningBookmarkedQuestionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked Questions ({count})'**
  String learningBookmarkedQuestionsHeader(int count);

  /// No description provided for @learningAcrossClasses.
  ///
  /// In en, this message translates to:
  /// **'Across GW & Category B'**
  String get learningAcrossClasses;

  /// No description provided for @learningFilteredByTopic.
  ///
  /// In en, this message translates to:
  /// **'Filtered by topic: {topic}'**
  String learningFilteredByTopic(String topic);

  /// No description provided for @learningCategoryQuestionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Category {code} Questions'**
  String learningCategoryQuestionsHeader(String code);

  /// No description provided for @learningQuestionsCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String learningQuestionsCountBadge(int count);

  /// No description provided for @learningNoQuestionsFilter.
  ///
  /// In en, this message translates to:
  /// **'No questions match the current filter'**
  String get learningNoQuestionsFilter;

  /// No description provided for @learningPaginationLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {totalPages} ({start}–{end} of {total})'**
  String learningPaginationLabel(
    int page,
    int totalPages,
    int start,
    int end,
    int total,
  );

  /// No description provided for @learningMultiBadge.
  ///
  /// In en, this message translates to:
  /// **'Multi'**
  String get learningMultiBadge;

  /// No description provided for @learningSingleBadge.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get learningSingleBadge;

  /// No description provided for @learningStatusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get learningStatusReviewed;

  /// No description provided for @learningStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get learningStatusInProgress;

  /// No description provided for @learningStatusViewed.
  ///
  /// In en, this message translates to:
  /// **'Viewed'**
  String get learningStatusViewed;

  /// No description provided for @learningFailedLoadQuestions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load catalog questions'**
  String get learningFailedLoadQuestions;

  /// No description provided for @learningFailedLoadUnits.
  ///
  /// In en, this message translates to:
  /// **'Failed to load learning units'**
  String get learningFailedLoadUnits;

  /// No description provided for @learningExamReadyBadge.
  ///
  /// In en, this message translates to:
  /// **'{ready} / {total} Exam-ready'**
  String learningExamReadyBadge(int ready, int total);

  /// No description provided for @learningPhaseStartUp.
  ///
  /// In en, this message translates to:
  /// **'Start-up phase'**
  String get learningPhaseStartUp;

  /// No description provided for @learningPhaseInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get learningPhaseInProgress;

  /// No description provided for @learningPhaseNearlyReady.
  ///
  /// In en, this message translates to:
  /// **'Nearly ready'**
  String get learningPhaseNearlyReady;

  /// No description provided for @learningPhaseExamReady.
  ///
  /// In en, this message translates to:
  /// **'Exam-ready'**
  String get learningPhaseExamReady;

  /// No description provided for @questionTitle.
  ///
  /// In en, this message translates to:
  /// **'Question #{number}'**
  String questionTitle(int number);

  /// No description provided for @questionNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Question #{number} not found'**
  String questionNotFoundTitle(int number);

  /// No description provided for @questionNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please verify the question number or select another topic in the catalog.'**
  String get questionNotFoundSubtitle;

  /// No description provided for @questionErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading question'**
  String get questionErrorLoading;

  /// No description provided for @questionMultipleChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple Choice'**
  String get questionMultipleChoice;

  /// No description provided for @questionSingleChoice.
  ///
  /// In en, this message translates to:
  /// **'Single Choice'**
  String get questionSingleChoice;

  /// No description provided for @questionReviewedBadge.
  ///
  /// In en, this message translates to:
  /// **'Reviewed ✓'**
  String get questionReviewedBadge;

  /// No description provided for @questionMarkAsReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark as reviewed'**
  String get questionMarkAsReviewed;

  /// No description provided for @questionTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic {id}: {topic}'**
  String questionTopicLabel(int id, String topic);

  /// No description provided for @questionTranslatingOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Translating question...'**
  String get questionTranslatingOnDevice;

  /// No description provided for @questionAiTranslationBadge.
  ///
  /// In en, this message translates to:
  /// **'AI Translation'**
  String get questionAiTranslationBadge;

  /// No description provided for @questionShowTranslationEn.
  ///
  /// In en, this message translates to:
  /// **'Show Translation (EN)'**
  String get questionShowTranslationEn;

  /// No description provided for @questionShowOriginalDe.
  ///
  /// In en, this message translates to:
  /// **'Show Original (DE)'**
  String get questionShowOriginalDe;

  /// No description provided for @questionEnglishUnavailableWarning.
  ///
  /// In en, this message translates to:
  /// **'English translation unavailable for this question · Showing original German'**
  String get questionEnglishUnavailableWarning;

  /// No description provided for @questionImageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image illustration unavailable'**
  String get questionImageUnavailable;

  /// No description provided for @questionSelectAllCorrect.
  ///
  /// In en, this message translates to:
  /// **'Select all correct options:'**
  String get questionSelectAllCorrect;

  /// No description provided for @questionSelectSingleCorrect.
  ///
  /// In en, this message translates to:
  /// **'Select the correct option:'**
  String get questionSelectSingleCorrect;

  /// No description provided for @questionSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String questionSelectedCount(int count);

  /// No description provided for @questionUnknownModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice: Question selection mode is unverified. Options cannot be selected.'**
  String get questionUnknownModeNotice;

  /// No description provided for @questionCorrectAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get questionCorrectAnswerLabel;

  /// No description provided for @questionIncorrectSelectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your selection (incorrect)'**
  String get questionIncorrectSelectionLabel;

  /// No description provided for @questionResultCorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct! Well done.'**
  String get questionResultCorrectTitle;

  /// No description provided for @questionResultIncorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect answer'**
  String get questionResultIncorrectTitle;

  /// No description provided for @questionMultipleHint.
  ///
  /// In en, this message translates to:
  /// **'Review the green highlighted options. In Austria, all correct options must be selected with no incorrect choices.'**
  String get questionMultipleHint;

  /// No description provided for @questionSingleHint.
  ///
  /// In en, this message translates to:
  /// **'Review the correct option highlighted in green above.'**
  String get questionSingleHint;

  /// No description provided for @questionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get questionTryAgain;

  /// No description provided for @questionChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get questionChecking;

  /// No description provided for @questionCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check Answer'**
  String get questionCheckAnswer;

  /// No description provided for @questionResetSelections.
  ///
  /// In en, this message translates to:
  /// **'Reset selections'**
  String get questionResetSelections;

  /// No description provided for @questionPracticeNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice: Question answering, answer selection, and interactive practice are enabled. Answer verification checks options against the official answer keys, and your study progress is saved automatically.'**
  String get questionPracticeNotice;

  /// No description provided for @questionErrUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Authentication required or session expired. Please sign in again.'**
  String get questionErrUnauthorized;

  /// No description provided for @questionErrKeyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Verification is temporarily unavailable for this question.'**
  String get questionErrKeyNotFound;

  /// No description provided for @questionErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to server. Please check your internet connection.'**
  String get questionErrNetwork;

  /// No description provided for @questionErrVerification.
  ///
  /// In en, this message translates to:
  /// **'Could not verify answer. Please check your internet connection.'**
  String get questionErrVerification;

  /// No description provided for @preCheckOfficialBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL POWERDRIVE EXAM'**
  String get preCheckOfficialBadge;

  /// No description provided for @preCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Start preliminary check'**
  String get preCheckTitle;

  /// No description provided for @preCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more examination classes to begin your preliminary driving theory test.'**
  String get preCheckSubtitle;

  /// No description provided for @preCheckAvailableClasses.
  ///
  /// In en, this message translates to:
  /// **'Available Driving Classes'**
  String get preCheckAvailableClasses;

  /// No description provided for @preCheckUnableLoadClasses.
  ///
  /// In en, this message translates to:
  /// **'Unable to load examination classes'**
  String get preCheckUnableLoadClasses;

  /// No description provided for @preCheckClassItemTitle.
  ///
  /// In en, this message translates to:
  /// **'{code} — {count} questions'**
  String preCheckClassItemTitle(String code, int count);

  /// No description provided for @preCheckClassGwDesc.
  ///
  /// In en, this message translates to:
  /// **'Grundwissen (General Knowledge - 1,041 Questions)'**
  String get preCheckClassGwDesc;

  /// No description provided for @preCheckClassBDesc.
  ///
  /// In en, this message translates to:
  /// **'Klasse B (Passenger Car - 374 Questions)'**
  String get preCheckClassBDesc;

  /// No description provided for @preCheckTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total: {count} questions including bonus questions'**
  String preCheckTotalQuestions(int count);

  /// No description provided for @preCheckSelectAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one class above'**
  String get preCheckSelectAtLeastOne;

  /// No description provided for @preCheckSelectedClasses.
  ///
  /// In en, this message translates to:
  /// **'Selected: {classes}'**
  String preCheckSelectedClasses(String classes);

  /// No description provided for @preCheckBonusNote.
  ///
  /// In en, this message translates to:
  /// **'Note: Official combined GW + B examination rules apply automatically when multiple classes are selected.'**
  String get preCheckBonusNote;

  /// No description provided for @examSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Preliminary Examination'**
  String get examSessionTitle;

  /// No description provided for @examExitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Examination?'**
  String get examExitDialogTitle;

  /// No description provided for @examExitDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current answers in this examination session will not be saved.'**
  String get examExitDialogMessage;

  /// No description provided for @examContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue Exam'**
  String get examContinueButton;

  /// No description provided for @examExitButton.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get examExitButton;

  /// No description provided for @examFinishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish Examination'**
  String get examFinishDialogTitle;

  /// No description provided for @examFinishDialogUnanswered.
  ///
  /// In en, this message translates to:
  /// **'You have answered {answered} of {total} questions.\n\n{unanswered} questions remain unanswered. Are you sure you want to finish and submit your exam?'**
  String examFinishDialogUnanswered(int answered, int total, int unanswered);

  /// No description provided for @examFinishDialogAllAnswered.
  ///
  /// In en, this message translates to:
  /// **'You have answered all {total} questions. Are you ready to submit your assessment?'**
  String examFinishDialogAllAnswered(int total);

  /// No description provided for @examReviewQuestionsButton.
  ///
  /// In en, this message translates to:
  /// **'Review Questions'**
  String get examReviewQuestionsButton;

  /// No description provided for @examFinishAndSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Finish & Submit'**
  String get examFinishAndSubmitButton;

  /// No description provided for @examSubmissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Submission failed. Please check your connection and try again.'**
  String get examSubmissionFailed;

  /// No description provided for @examNoQuestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No examination questions available for the selected classes.'**
  String get examNoQuestionsAvailable;

  /// No description provided for @examReturnButton.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get examReturnButton;

  /// No description provided for @examGoBackButton.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get examGoBackButton;

  /// No description provided for @examDemoBanner.
  ///
  /// In en, this message translates to:
  /// **'Preliminary Examination · Timed Assessment'**
  String get examDemoBanner;

  /// No description provided for @examTimeExpiredSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Time is up! Submitting your examination...'**
  String get examTimeExpiredSubmitting;

  /// No description provided for @examAutoSubmittedBadge.
  ///
  /// In en, this message translates to:
  /// **'Automatically submitted when the 30-minute timer ended'**
  String get examAutoSubmittedBadge;

  /// No description provided for @examCounter.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String examCounter(int current, int total);

  /// No description provided for @examSelectAllCorrectAnswers.
  ///
  /// In en, this message translates to:
  /// **'Select all correct answers:'**
  String get examSelectAllCorrectAnswers;

  /// No description provided for @examSelectSingleCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Select the correct answer:'**
  String get examSelectSingleCorrectAnswer;

  /// No description provided for @examDiagramTitle.
  ///
  /// In en, this message translates to:
  /// **'Driving Theory Situation'**
  String get examDiagramTitle;

  /// No description provided for @examDiagramSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Road traffic situation in Austria (Class {code})'**
  String examDiagramSubtitle(String code);

  /// No description provided for @examAuthRequiredError.
  ///
  /// In en, this message translates to:
  /// **'You must be signed in to submit an examination.'**
  String get examAuthRequiredError;

  /// No description provided for @examNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error: Could not reach the examination server. Please check your internet connection.'**
  String get examNetworkError;

  /// No description provided for @examResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Assessment Result'**
  String get examResultTitle;

  /// No description provided for @examResultCompletedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Preliminary Check Completed!'**
  String get examResultCompletedHeadline;

  /// No description provided for @examResultSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is your examination assessment summary.'**
  String get examResultSummarySubtitle;

  /// No description provided for @examResultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'ASSESSMENT NOTICE: Practice mode follows official Austrian difficulty point rules. Official exam approval remains subject to licensed authority testing.'**
  String get examResultDisclaimer;

  /// No description provided for @examResultScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'ASSESSMENT SCORE'**
  String get examResultScoreLabel;

  /// No description provided for @examResultPendingReview.
  ///
  /// In en, this message translates to:
  /// **'PENDING REVIEW'**
  String get examResultPendingReview;

  /// No description provided for @examResultStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Review (Ungraded)'**
  String get examResultStatusPending;

  /// No description provided for @examResultStatusPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get examResultStatusPassed;

  /// No description provided for @examResultStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get examResultStatusFailed;

  /// No description provided for @examResultCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get examResultCorrect;

  /// No description provided for @examResultPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get examResultPoints;

  /// No description provided for @examResultTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get examResultTotalQuestions;

  /// No description provided for @examResultClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get examResultClasses;

  /// No description provided for @examResultReturnDashboard.
  ///
  /// In en, this message translates to:
  /// **'Return to Dashboard'**
  String get examResultReturnDashboard;

  /// No description provided for @examResultViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View Exam History'**
  String get examResultViewHistory;

  /// No description provided for @examResultStartAnother.
  ///
  /// In en, this message translates to:
  /// **'Start Another Preliminary Check'**
  String get examResultStartAnother;

  /// No description provided for @examMistakesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Mistakes ({count})'**
  String examMistakesSectionTitle(int count);

  /// No description provided for @examMistakesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review incorrect or unanswered questions below and tap to inspect the correct answer.'**
  String get examMistakesSubtitle;

  /// No description provided for @examNoMistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect score — no mistakes!'**
  String get examNoMistakesTitle;

  /// No description provided for @examNoMistakesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You answered every question in this preliminary examination correctly.'**
  String get examNoMistakesSubtitle;

  /// No description provided for @examOutcomeIncorrectBadge.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get examOutcomeIncorrectBadge;

  /// No description provided for @examOutcomeUnansweredBadge.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get examOutcomeUnansweredBadge;

  /// No description provided for @examYourAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get examYourAnswerLabel;

  /// No description provided for @examNoOptionSelected.
  ///
  /// In en, this message translates to:
  /// **'No answer selected'**
  String get examNoOptionSelected;

  /// No description provided for @examCheckCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show Correct Answer'**
  String get examCheckCorrectAnswer;

  /// No description provided for @examCorrectAnswerHeading.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get examCorrectAnswerHeading;

  /// No description provided for @examLoadingCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Loading answer...'**
  String get examLoadingCorrectAnswer;

  /// No description provided for @examCorrectAnswerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the answer right now. Please check your connection.'**
  String get examCorrectAnswerUnavailable;

  /// No description provided for @examOpenQuestionDetail.
  ///
  /// In en, this message translates to:
  /// **'Open Question'**
  String get examOpenQuestionDetail;

  /// No description provided for @examHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your preliminary exams'**
  String get examHistoryTitle;

  /// No description provided for @examHistoryFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load exam history: {error}'**
  String examHistoryFailedLoad(String error);

  /// No description provided for @examHistoryLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED EXAM HISTORY · SYNCED'**
  String get examHistoryLiveBadge;

  /// No description provided for @examHistoryMockBadge.
  ///
  /// In en, this message translates to:
  /// **'AUDIT STATISTICS · HISTORICAL ATTEMPTS (DEMO)'**
  String get examHistoryMockBadge;

  /// No description provided for @examHistoryHeader.
  ///
  /// In en, this message translates to:
  /// **'Preliminary Audits'**
  String get examHistoryHeader;

  /// No description provided for @examHistoryTotalTaken.
  ///
  /// In en, this message translates to:
  /// **'Total examinations taken: {count}'**
  String examHistoryTotalTaken(int count);

  /// No description provided for @examHistoryStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start new preliminary check'**
  String get examHistoryStartNew;

  /// No description provided for @examHistoryTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance Trend'**
  String get examHistoryTrendTitle;

  /// No description provided for @examHistoryScoreProgression.
  ///
  /// In en, this message translates to:
  /// **'Score Progression (%)'**
  String get examHistoryScoreProgression;

  /// No description provided for @examHistoryTarget.
  ///
  /// In en, this message translates to:
  /// **'Target: 80%'**
  String get examHistoryTarget;

  /// No description provided for @examHistorySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Examination History'**
  String get examHistorySectionTitle;

  /// No description provided for @examHistoryPointsOf.
  ///
  /// In en, this message translates to:
  /// **'{scored} points of {total}'**
  String examHistoryPointsOf(int scored, int total);

  /// No description provided for @examHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No preliminary exams taken yet'**
  String get examHistoryEmptyTitle;

  /// No description provided for @examHistoryEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete a preliminary check to record your progress and track performance trends.'**
  String get examHistoryEmptySubtitle;

  /// No description provided for @examHistoryTakeFirst.
  ///
  /// In en, this message translates to:
  /// **'Take First Preliminary Check'**
  String get examHistoryTakeFirst;

  /// No description provided for @progressLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE AUSTRIAN LEARNING ACTIVITY · SYNCED'**
  String get progressLiveBadge;

  /// No description provided for @progressOfflineCachedBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE MODE · SHOWING CACHED DATA (MAY BE OUTDATED)'**
  String get progressOfflineCachedBadge;

  /// No description provided for @progressDemoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEVELOPMENT PREVIEW · DEMO MODE'**
  String get progressDemoBadge;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning progress'**
  String get progressTitle;

  /// No description provided for @progressLiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Real-time overview of your question study progress, verified answer accuracy, topic completion, and exam results.'**
  String get progressLiveSubtitle;

  /// No description provided for @progressDemoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your overall learning statistics, Leitner box distribution, and individual topic progress.'**
  String get progressDemoSubtitle;

  /// No description provided for @progressFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load learning progress'**
  String get progressFailedLoad;

  /// No description provided for @progressFailedDemoLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load learning analytics'**
  String get progressFailedDemoLoad;

  /// No description provided for @progressMetricAttempted.
  ///
  /// In en, this message translates to:
  /// **'ATTEMPTED'**
  String get progressMetricAttempted;

  /// No description provided for @progressMetricAttemptedSub.
  ///
  /// In en, this message translates to:
  /// **'Questions Answered'**
  String get progressMetricAttemptedSub;

  /// No description provided for @progressMetricViewed.
  ///
  /// In en, this message translates to:
  /// **'VIEWED'**
  String get progressMetricViewed;

  /// No description provided for @progressMetricViewedSub.
  ///
  /// In en, this message translates to:
  /// **'Questions Opened'**
  String get progressMetricViewedSub;

  /// No description provided for @progressMetricReviewed.
  ///
  /// In en, this message translates to:
  /// **'REVIEWED'**
  String get progressMetricReviewed;

  /// No description provided for @progressMetricReviewedSub.
  ///
  /// In en, this message translates to:
  /// **'Marked Reviewed'**
  String get progressMetricReviewedSub;

  /// No description provided for @progressMetricInProgress.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get progressMetricInProgress;

  /// No description provided for @progressMetricInProgressSub.
  ///
  /// In en, this message translates to:
  /// **'Options Selected'**
  String get progressMetricInProgressSub;

  /// No description provided for @progressMetricAvailable.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE'**
  String get progressMetricAvailable;

  /// No description provided for @progressMetricAvailableSub.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get progressMetricAvailableSub;

  /// No description provided for @progressAccuracyCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified Answer Accuracy'**
  String get progressAccuracyCardTitle;

  /// No description provided for @progressAccuracyNoGraded.
  ///
  /// In en, this message translates to:
  /// **'No graded practice or exam answers recorded yet'**
  String get progressAccuracyNoGraded;

  /// No description provided for @progressCorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get progressCorrectLabel;

  /// No description provided for @progressIncorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get progressIncorrectLabel;

  /// No description provided for @progressAccuracyLabel.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get progressAccuracyLabel;

  /// No description provided for @progressStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Study Streak'**
  String get progressStreakLabel;

  /// No description provided for @progressStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{0 days} =1{1 day} other{{days} days}}'**
  String progressStreakDays(int days);

  /// No description provided for @progressModuleBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress by Category'**
  String get progressModuleBreakdownTitle;

  /// No description provided for @progressCategoryGw.
  ///
  /// In en, this message translates to:
  /// **'General Knowledge'**
  String get progressCategoryGw;

  /// No description provided for @progressCategoryB.
  ///
  /// In en, this message translates to:
  /// **'Passenger Car'**
  String get progressCategoryB;

  /// No description provided for @progressBookmarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked Questions'**
  String get progressBookmarksLabel;

  /// No description provided for @progressBookmarksSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String progressBookmarksSaved(int count);

  /// No description provided for @progressTopicsCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic-wise Progress'**
  String get progressTopicsCompletionTitle;

  /// No description provided for @progressCompletedTopicsSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} topics completed'**
  String progressCompletedTopicsSummary(int completed, int total);

  /// No description provided for @progressTopicCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get progressTopicCompletedBadge;

  /// No description provided for @progressNoTopicsLive.
  ///
  /// In en, this message translates to:
  /// **'Topic breakdown will appear once catalog questions are loaded.'**
  String get progressNoTopicsLive;

  /// No description provided for @progressLatestExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest Examination Result'**
  String get progressLatestExamTitle;

  /// No description provided for @progressExamSummaryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No exams taken yet} =1{1 examination taken} other{{count} examinations taken}}'**
  String progressExamSummaryCount(int count);

  /// No description provided for @progressViewAllExams.
  ///
  /// In en, this message translates to:
  /// **'All Exam History'**
  String get progressViewAllExams;

  /// No description provided for @progressNoExamsYet.
  ///
  /// In en, this message translates to:
  /// **'No preliminary exams recorded yet. Take a preliminary check to track exam scores.'**
  String get progressNoExamsYet;

  /// No description provided for @progressRecentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Practice Activity'**
  String get progressRecentActivityTitle;

  /// No description provided for @progressEmptyRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent practice activity'**
  String get progressEmptyRecentTitle;

  /// No description provided for @progressEmptyRecentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions you open or check in the Learning tab will appear here.'**
  String get progressEmptyRecentSubtitle;

  /// No description provided for @progressStatusCorrectBadge.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get progressStatusCorrectBadge;

  /// No description provided for @progressStatusIncorrectBadge.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get progressStatusIncorrectBadge;

  /// No description provided for @progressDemoOverallStats.
  ///
  /// In en, this message translates to:
  /// **'Overall Learning Statistics'**
  String get progressDemoOverallStats;

  /// No description provided for @progressDemoQuestionsStudied.
  ///
  /// In en, this message translates to:
  /// **'STUDIED'**
  String get progressDemoQuestionsStudied;

  /// No description provided for @progressDemoQuestionsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Questions answered'**
  String get progressDemoQuestionsAnswered;

  /// No description provided for @progressDemoLevel.
  ///
  /// In en, this message translates to:
  /// **'LEVEL'**
  String get progressDemoLevel;

  /// No description provided for @progressDemoMilestoneRank.
  ///
  /// In en, this message translates to:
  /// **'Milestone rank'**
  String get progressDemoMilestoneRank;

  /// No description provided for @progressDemoReadyToBegin.
  ///
  /// In en, this message translates to:
  /// **'Ready to begin? Practice questions in the Learning tab to build up your knowledge rank.'**
  String get progressDemoReadyToBegin;

  /// No description provided for @progressDemoPerTopic.
  ///
  /// In en, this message translates to:
  /// **'Progress per topic'**
  String get progressDemoPerTopic;

  /// No description provided for @progressDemoNoTopicAnalytics.
  ///
  /// In en, this message translates to:
  /// **'No topic analytics available'**
  String get progressDemoNoTopicAnalytics;

  /// No description provided for @progressChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Distribution by subject level'**
  String get progressChartTitle;

  /// No description provided for @progressChartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leitner distribution across study boxes (Fach 0 – 3)'**
  String get progressChartSubtitle;

  /// No description provided for @progressChartFootnote.
  ///
  /// In en, this message translates to:
  /// **'Note: Distribution percentages reflect current demo telemetry.'**
  String get progressChartFootnote;

  /// No description provided for @progressFach0Desc.
  ///
  /// In en, this message translates to:
  /// **'New / not correct'**
  String get progressFach0Desc;

  /// No description provided for @progressFach1Desc.
  ///
  /// In en, this message translates to:
  /// **'1x correct'**
  String get progressFach1Desc;

  /// No description provided for @progressFach2Desc.
  ///
  /// In en, this message translates to:
  /// **'2x in a row'**
  String get progressFach2Desc;

  /// No description provided for @progressFach3Desc.
  ///
  /// In en, this message translates to:
  /// **'Ready for exam'**
  String get progressFach3Desc;

  /// No description provided for @progressTopicAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered: {answered} / {total}'**
  String progressTopicAnswered(int answered, int total);

  /// No description provided for @progressTopicExamReady.
  ///
  /// In en, this message translates to:
  /// **'Exam ready: {count}'**
  String progressTopicExamReady(int count);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileDemoModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline Demo Mode'**
  String get profileDemoModeBadge;

  /// No description provided for @profileCloudSyncedBadge.
  ///
  /// In en, this message translates to:
  /// **'Active · Synced'**
  String get profileCloudSyncedBadge;

  /// No description provided for @profileStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Statistics (Verified)'**
  String get profileStatsTitle;

  /// No description provided for @profileStatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your recorded learning progress and preliminary exam results.'**
  String get profileStatsSubtitle;

  /// No description provided for @profileMetricViewed.
  ///
  /// In en, this message translates to:
  /// **'Viewed'**
  String get profileMetricViewed;

  /// No description provided for @profileMetricReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get profileMetricReviewed;

  /// No description provided for @profileMetricBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get profileMetricBookmarked;

  /// No description provided for @profileMetricPreExams.
  ///
  /// In en, this message translates to:
  /// **'Preliminary Exams'**
  String get profileMetricPreExams;

  /// No description provided for @profileMetricOfQuestions.
  ///
  /// In en, this message translates to:
  /// **'of {total} questions'**
  String profileMetricOfQuestions(int total);

  /// No description provided for @profileMetricGwBBreakdown.
  ///
  /// In en, this message translates to:
  /// **'GW: {gw} | B: {b}'**
  String profileMetricGwBBreakdown(int gw, int b);

  /// No description provided for @profileMetricSavedReview.
  ///
  /// In en, this message translates to:
  /// **'Saved for review'**
  String get profileMetricSavedReview;

  /// No description provided for @profileMetricBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best: {percent}%'**
  String profileMetricBestScore(String percent);

  /// No description provided for @profileMetricNoExams.
  ///
  /// In en, this message translates to:
  /// **'No exam taken yet'**
  String get profileMetricNoExams;

  /// No description provided for @profileSettingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Options'**
  String get profileSettingsSectionTitle;

  /// No description provided for @profileActionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileActionEditTitle;

  /// No description provided for @profileActionEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update display name and account info'**
  String get profileActionEditSubtitle;

  /// No description provided for @profileActionLangTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Language'**
  String get profileActionLangTitle;

  /// No description provided for @profileActionSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get profileActionSettingsTitle;

  /// No description provided for @profileActionSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, app info, and legal'**
  String get profileActionSettingsSubtitle;

  /// No description provided for @profileActionHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Driving School Support'**
  String get profileActionHelpTitle;

  /// No description provided for @profileActionHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exam rules and support'**
  String get profileActionHelpSubtitle;

  /// No description provided for @profileActionAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Powerdrive'**
  String get profileActionAboutTitle;

  /// No description provided for @profileActionAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (BMK Syllabus)'**
  String get profileActionAboutSubtitle;

  /// No description provided for @profileActionPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profileActionPrivacyTitle;

  /// No description provided for @profileActionPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'GDPR and data protection at Powerdrive'**
  String get profileActionPrivacySubtitle;

  /// No description provided for @profileActionTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get profileActionTermsTitle;

  /// No description provided for @profileActionTermsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Legal conditions for learners'**
  String get profileActionTermsSubtitle;

  /// No description provided for @profileLogoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogoutButton;

  /// No description provided for @profileLogoutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogoutDialogTitle;

  /// No description provided for @profileLogoutDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your Powerdrive account?'**
  String get profileLogoutDialogMessage;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Account Details'**
  String get editProfileSectionTitle;

  /// No description provided for @editProfileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Max Mustermann'**
  String get editProfileNameHint;

  /// No description provided for @editProfileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get editProfileNameRequired;

  /// No description provided for @editProfileNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters long.'**
  String get editProfileNameTooShort;

  /// No description provided for @editProfileNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must not exceed 50 characters.'**
  String get editProfileNameTooLong;

  /// No description provided for @editProfileEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Email is your fixed sign-in identity and cannot be changed here.'**
  String get editProfileEmailHelper;

  /// No description provided for @editProfileSyncNotice.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved automatically to your Powerdrive profile.'**
  String get editProfileSyncNotice;

  /// No description provided for @editProfileSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileSaveButton;

  /// No description provided for @editProfileSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get editProfileSuccess;

  /// No description provided for @editProfileError.
  ///
  /// In en, this message translates to:
  /// **'Error updating profile: {error}'**
  String editProfileError(String error);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language & Localization'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsSectionAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get settingsSectionAppInfo;

  /// No description provided for @settingsDiagVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get settingsDiagVersionLabel;

  /// No description provided for @settingsDiagVersionValue.
  ///
  /// In en, this message translates to:
  /// **'1.0.0'**
  String get settingsDiagVersionValue;

  /// No description provided for @settingsDiagCurriculumLabel.
  ///
  /// In en, this message translates to:
  /// **'Driving Syllabus'**
  String get settingsDiagCurriculumLabel;

  /// No description provided for @settingsDiagCurriculumValue.
  ///
  /// In en, this message translates to:
  /// **'Austria BMK (Classes GW & B)'**
  String get settingsDiagCurriculumValue;

  /// No description provided for @settingsSectionInfoLegal.
  ///
  /// In en, this message translates to:
  /// **'Information & Legal'**
  String get settingsSectionInfoLegal;

  /// No description provided for @settingsPrivacyAdChoices.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Ad Choices'**
  String get settingsPrivacyAdChoices;

  /// No description provided for @settingsPrivacyAdChoicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage EU GDPR ad consent preferences'**
  String get settingsPrivacyAdChoicesSubtitle;

  /// No description provided for @settingsTermsShort.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsShort;

  /// No description provided for @languageScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Language / Sprache'**
  String get languageScreenTitle;

  /// No description provided for @languageSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Exam Language'**
  String get languageSelectTitle;

  /// No description provided for @languageSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for practice questions and the user interface.'**
  String get languageSelectSubtitle;

  /// No description provided for @languageGermanTitle.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGermanTitle;

  /// No description provided for @languageGermanBadge.
  ///
  /// In en, this message translates to:
  /// **'Complete (100%)'**
  String get languageGermanBadge;

  /// No description provided for @languageGermanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official Austrian driving license syllabus (BMK)'**
  String get languageGermanSubtitle;

  /// No description provided for @languageEnglishTitle.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishTitle;

  /// No description provided for @languageEnglishBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified + On-Device AI'**
  String get languageEnglishBadge;

  /// No description provided for @languageEnglishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified English (GW 1 & 2) + On-device AI translation for remaining questions'**
  String get languageEnglishSubtitle;

  /// No description provided for @languageNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Syllabus Notice'**
  String get languageNoticeTitle;

  /// No description provided for @languageNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'The official Austrian BMK question catalogue is authored in German. Verified English translations are provided for GW Topics 1 & 2, and remaining German-only questions are translated automatically on your device with an option to view the original German text anytime.'**
  String get languageNoticeBody;

  /// No description provided for @languageConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selection'**
  String get languageConfirmButton;

  /// No description provided for @languageChangedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Language set to {language}.'**
  String languageChangedSnackbar(String language);

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpTitle;

  /// No description provided for @helpDeskTitle.
  ///
  /// In en, this message translates to:
  /// **'Powerdrive Support Desk'**
  String get helpDeskTitle;

  /// No description provided for @helpDeskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official Driving School & Technical Support'**
  String get helpDeskSubtitle;

  /// No description provided for @helpContactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Support Email'**
  String get helpContactEmailLabel;

  /// No description provided for @helpContactDeveloperLabel.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get helpContactDeveloperLabel;

  /// No description provided for @helpContactResponseLabel.
  ///
  /// In en, this message translates to:
  /// **'Response Time'**
  String get helpContactResponseLabel;

  /// No description provided for @helpContactResponseValue.
  ///
  /// In en, this message translates to:
  /// **'24 to 48 business hours'**
  String get helpContactResponseValue;

  /// No description provided for @helpExamRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Driving Exam Rules in Austria'**
  String get helpExamRulesTitle;

  /// No description provided for @helpExamRulesHeader.
  ///
  /// In en, this message translates to:
  /// **'Official PC Exam Structure'**
  String get helpExamRulesHeader;

  /// No description provided for @helpExamRulesBody.
  ///
  /// In en, this message translates to:
  /// **'• Passing threshold: At least 80% of total points per module.\n• Time limit: Maximum 30 to 45 minutes per exam section.\n• Multiple-Choice: Up to 4 answers per question, 1 to 4 can be correct.\n• Core & Supplementary Questions: Incorrect core questions exclude follow-up questions.'**
  String get helpExamRulesBody;

  /// No description provided for @helpLinkPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get helpLinkPrivacy;

  /// No description provided for @helpLinkTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get helpLinkTerms;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Powerdrive'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Official Austrian Driving License Exam Preparation'**
  String get aboutSubtitle;

  /// No description provided for @aboutVersionBadge.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get aboutVersionBadge;

  /// No description provided for @aboutSyllabusTitle.
  ///
  /// In en, this message translates to:
  /// **'Official Exam Syllabus'**
  String get aboutSyllabusTitle;

  /// No description provided for @aboutSyllabusBody.
  ///
  /// In en, this message translates to:
  /// **'The question catalogue is based on guidelines from the Austrian Federal Ministry for Climate Action, Environment, Energy, Mobility, Innovation and Technology (BMK) for license classes Grundwissen (GW) and Passenger Cars (B).'**
  String get aboutSyllabusBody;

  /// No description provided for @aboutPublisherTitle.
  ///
  /// In en, this message translates to:
  /// **'Publisher & Development'**
  String get aboutPublisherTitle;

  /// No description provided for @aboutCompanyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get aboutCompanyLabel;

  /// No description provided for @aboutContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get aboutContactLabel;

  /// No description provided for @aboutLinkPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutLinkPrivacy;

  /// No description provided for @aboutLinkTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get aboutLinkTerms;

  /// No description provided for @aboutLinkSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get aboutLinkSupport;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTermsTitle;

  /// No description provided for @legalPrivacyHeader.
  ///
  /// In en, this message translates to:
  /// **'Privacy at Powerdrive'**
  String get legalPrivacyHeader;

  /// No description provided for @legalTermsHeader.
  ///
  /// In en, this message translates to:
  /// **'General Terms and Conditions'**
  String get legalTermsHeader;

  /// No description provided for @legalUpdatedDate.
  ///
  /// In en, this message translates to:
  /// **'Effective: November 24, 2026 · Arshina IoT Solutions'**
  String get legalUpdatedDate;

  /// No description provided for @legalPrivacySec1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Controller and Scope'**
  String get legalPrivacySec1Title;

  /// No description provided for @legalPrivacySec1Body.
  ///
  /// In en, this message translates to:
  /// **'This Privacy Policy applies to the mobile application \"Powerdrive Learning\", operated by Arshina IoT Solutions.\n\nWe process personal data strictly in accordance with statutory regulations (GDPR, DSG, TKG).'**
  String get legalPrivacySec1Body;

  /// No description provided for @legalPrivacySec2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Collected Data & Purposes'**
  String get legalPrivacySec2Title;

  /// No description provided for @legalPrivacySec2Body.
  ///
  /// In en, this message translates to:
  /// **'• Account & Sign-In:\nYour email address and sign-in credentials are used solely for secure account authentication.\n\n• Learning Progress & Exam Results:\nYour practiced questions, bookmarks, and preliminary exam results are saved to track your study progress across sessions.\n\n• Advertising (Google AdMob):\nFree accounts display Google AdMob banner and interstitial ads. In EEA regions, ad personalization requires your explicit GDPR consent, which you can update anytime in App Settings.'**
  String get legalPrivacySec2Body;

  /// No description provided for @legalPrivacySec3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Infrastructure & Security'**
  String get legalPrivacySec3Title;

  /// No description provided for @legalPrivacySec3Body.
  ///
  /// In en, this message translates to:
  /// **'All communication between the app and our servers is encrypted using modern TLS/HTTPS security standards.'**
  String get legalPrivacySec3Body;

  /// No description provided for @legalPrivacySec4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Your Rights (GDPR)'**
  String get legalPrivacySec4Title;

  /// No description provided for @legalPrivacySec4Body.
  ///
  /// In en, this message translates to:
  /// **'You have the right to access, rectification, erasure, restriction of processing, and data portability. To delete your account or data, contact info@arishnaiotsolutions.com.'**
  String get legalPrivacySec4Body;

  /// No description provided for @legalPrivacySec5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Data Protection Contact'**
  String get legalPrivacySec5Title;

  /// No description provided for @legalPrivacySec5Body.
  ///
  /// In en, this message translates to:
  /// **'Arshina IoT Solutions\nSupport Email: info@arishnaiotsolutions.com\nResponse Time: Within 24 to 48 business hours.'**
  String get legalPrivacySec5Body;

  /// No description provided for @legalTermsSec1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Scope & Subject Matter'**
  String get legalTermsSec1Title;

  /// No description provided for @legalTermsSec1Body.
  ///
  /// In en, this message translates to:
  /// **'These Terms of Service govern the use of \"Powerdrive Learning\". The app supports theoretical preparation for the official Austrian driving license examination (Classes GW and B).'**
  String get legalTermsSec1Body;

  /// No description provided for @legalTermsSec2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Usage Rights & Copyright'**
  String get legalTermsSec2Title;

  /// No description provided for @legalTermsSec2Body.
  ///
  /// In en, this message translates to:
  /// **'The official question catalogue and exam questions are subject to specifications of the Austrian Federal Ministry (BMK). All software components, UI designs, and media assets are protected by copyright.'**
  String get legalTermsSec2Body;

  /// No description provided for @legalTermsSec3Title.
  ///
  /// In en, this message translates to:
  /// **'3. User Account & Obligations'**
  String get legalTermsSec3Title;

  /// No description provided for @legalTermsSec3Body.
  ///
  /// In en, this message translates to:
  /// **'Users must keep login credentials confidential and must not grant unauthorized third-party access. Each account is intended for one individual learner.'**
  String get legalTermsSec3Body;

  /// No description provided for @legalTermsSec4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Disclaimer for Exam Outcomes'**
  String get legalTermsSec4Title;

  /// No description provided for @legalTermsSec4Body.
  ///
  /// In en, this message translates to:
  /// **'Powerdrive Learning offers a structured learning and preliminary examination system. Passing practice exercises or preliminary checks in the app does not guarantee passing the official computer examination at the competent authority.'**
  String get legalTermsSec4Body;

  /// No description provided for @legalTermsSec5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Changes & Contact'**
  String get legalTermsSec5Title;

  /// No description provided for @legalTermsSec5Body.
  ///
  /// In en, this message translates to:
  /// **'Arshina IoT Solutions reserves the right to update these terms as needed. Inquiries may be directed to info@arishnaiotsolutions.com.'**
  String get legalTermsSec5Body;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
