// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Powerdrive Learning';

  @override
  String get appShortTitle => 'Powerdrive';

  @override
  String get appTagline => 'Austrian Driver Training Platform';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navLearning => 'Learning';

  @override
  String get navPreCheck => 'Pre-Check';

  @override
  String get navProgress => 'Progress';

  @override
  String get backTooltip => 'Back';

  @override
  String get switchLanguageTooltip => 'Switch language';

  @override
  String get myProfileTooltip => 'My profile';

  @override
  String get aboutPowerdriveTooltip => 'About Powerdrive';

  @override
  String get editProfileTooltip => 'Edit profile';

  @override
  String get bookmarkQuestionTooltip => 'Bookmark question';

  @override
  String get removeBookmarkTooltip => 'Remove bookmark';

  @override
  String get exitExamTooltip => 'Exit exam';

  @override
  String get closeResultTooltip => 'Close result';

  @override
  String get clearFilterTooltip => 'Clear topic filter';

  @override
  String get togglePasswordVisibilityTooltip => 'Toggle password visibility';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Close';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonPrevious => 'Previous';

  @override
  String get commonNext => 'Next';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonResume => 'Resume';

  @override
  String get commonStudent => 'Student';

  @override
  String get commonNotSet => 'Not set';

  @override
  String commonQuestionsUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questions',
      one: 'question',
    );
    return '$_temp0';
  }

  @override
  String commonPointsCount(int count) {
    return '$count Points';
  }

  @override
  String get authLoginWelcome => 'Welcome back';

  @override
  String get authLoginSubtitle =>
      'Sign in to continue your Austrian driving theory training';

  @override
  String get authEmailLabel => 'Email Address';

  @override
  String get authEmailHint => 'name@example.com';

  @override
  String get authEmailRequired => 'Please enter your email address.';

  @override
  String get authEmailInvalid => 'Please enter a valid email address.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authPasswordRequired => 'Please enter your password.';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authOrDivider => 'OR';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authRegisterNow => 'Register now';

  @override
  String get authExploreDemoMode => 'Explore Demo Mode (Offline)';

  @override
  String get authRegisterTitle => 'Create an account';

  @override
  String get authRegisterSubtitle =>
      'Start preparing for your Austrian driving licence exam';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authFullNameHint => 'e.g. Max Mustermann';

  @override
  String get authNameRequired => 'Please enter your name.';

  @override
  String get authPasswordMinLabel => 'Password (min. 6 characters)';

  @override
  String get authPasswordMinError => 'Password must be at least 6 characters.';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authPasswordsMismatch => 'Passwords do not match.';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authAlreadyHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authForgotTitle => 'Reset your password';

  @override
  String get authForgotSubtitle =>
      'Enter your registered email address and we will send you a password reset link.';

  @override
  String get authResetEmailSentTitle => 'Password Reset Email Sent';

  @override
  String authResetEmailSentBody(String email) {
    return 'Please check your inbox at $email and follow the instructions to reset your password.';
  }

  @override
  String get authBackToSignIn => 'Back to Sign In';

  @override
  String get authSendResetLink => 'Send Reset Link';

  @override
  String get authErrInvalidCredentials =>
      'Invalid email or password. Please check your credentials.';

  @override
  String get authErrEmailInUse =>
      'An account already exists for this email address.';

  @override
  String get authErrWeakPassword =>
      'The password is too weak. Please use at least 6 characters.';

  @override
  String get authErrUserDisabled =>
      'This user account has been disabled. Please contact support.';

  @override
  String get authErrNetwork =>
      'Network connection error. Please check your internet connection.';

  @override
  String get authErrGoogleCancelled => 'Google sign-in was cancelled.';

  @override
  String get authErrGoogleConfig =>
      'Google sign-in configuration error. Please verify app signing configuration.';

  @override
  String get authErrGeneric =>
      'An unexpected authentication error occurred. Please try again.';

  @override
  String get dashboardLiveBanner => 'Official Austrian Platform · Active';

  @override
  String get dashboardDemoBanner => 'Development Mode · Local Mock Data';

  @override
  String dashboardWelcomeUser(String userName) {
    return 'Welcome, $userName!';
  }

  @override
  String get dashboardRoleCandidate => 'Theory Candidate';

  @override
  String get dashboardIntroText =>
      'It\'s great to have you here! Choose how you would like to continue:';

  @override
  String get dashboardContinueLearning => 'Continue Learning';

  @override
  String dashboardResumeQuestion(int number, String module) {
    return 'Resume Question #$number ($module)';
  }

  @override
  String get dashboardActionPracticeTitle => 'Practice exam questions';

  @override
  String get dashboardActionPracticeSubtitle =>
      'Study Official GW & Class B theory modules';

  @override
  String get dashboardActionPreCheckTitle => 'Start preliminary check';

  @override
  String get dashboardActionPreCheckSubtitle =>
      'Timed 30-minute exam with instant results';

  @override
  String get dashboardActionStatsTitle => 'Preliminary audit statistics';

  @override
  String get dashboardActionStatsSubtitle =>
      'Review past attempts, scores & readiness';

  @override
  String get dashboardProgressTitle => 'Your learning progress';

  @override
  String get dashboardProgressViewDetails => 'View full analytics';

  @override
  String get dashboardBox0Title => 'Box 0';

  @override
  String get dashboardBox0Label => 'New or not correct';

  @override
  String get dashboardSubject1Title => 'Subject 1';

  @override
  String get dashboardSubject1Label => '1x correct';

  @override
  String get dashboardSubject2Title => 'Subject 2';

  @override
  String get dashboardSubject2Label => 'Correct twice in a row';

  @override
  String get dashboardSubject3Title => 'Subject 3';

  @override
  String get dashboardSubject3Label => 'Ready for the exam';

  @override
  String get dashboardTipLabel => 'STUDY TIP';

  @override
  String get dashboardTipText =>
      'Tip: You can switch to the pre-test at any time to test your progress!';

  @override
  String get dashboardErrorLoadProgress => 'Failed to load learning progress';

  @override
  String get learningLiveBanner => 'Official Austrian Catalogue · Active';

  @override
  String get learningDemoBanner => 'Development Mode · Local Mock Data';

  @override
  String get learningHeaderTitle => 'Your learning units at a glance';

  @override
  String get learningQuestionNumberLabel => 'Question number:';

  @override
  String get learningSearchHint => 'e.g. 1278';

  @override
  String get learningCallButton => 'Call';

  @override
  String get learningEnterQuestionNumberError =>
      'Please enter a question number';

  @override
  String get learningValidNumberError =>
      'Please enter a valid numeric number (e.g. 1278)';

  @override
  String learningQuestionNotFound(int number) {
    return 'Question #$number was not found in the catalog.';
  }

  @override
  String learningFailedToLoadClasses(String error) {
    return 'Failed to load classes: $error';
  }

  @override
  String learningClassLabel(String code) {
    return 'Class $code';
  }

  @override
  String get learningClassGwDesc =>
      'Austrian General Driving Knowledge (Grundwissen)';

  @override
  String get learningClassBDesc => 'Austrian Class B Passenger Car Theory';

  @override
  String learningContinueBannerQuestion(int number, String module) {
    return 'Question #$number ($module)';
  }

  @override
  String learningTabQuestions(int count) {
    return 'Questions ($count)';
  }

  @override
  String learningTabTopics(int count) {
    return 'Topics ($count)';
  }

  @override
  String learningTabBookmarks(int count) {
    return 'Bookmarks ($count)';
  }

  @override
  String get learningNoUnitsAvailable =>
      'No learning units available for this class';

  @override
  String get learningFailedLoadBookmarks => 'Failed to load bookmarks';

  @override
  String get learningNoBookmarksTitle => 'No bookmarked questions yet';

  @override
  String get learningNoBookmarksSubtitle =>
      'Tap the bookmark icon on any question in GW or Category B to save it for quick review.';

  @override
  String learningBookmarkedQuestionsHeader(int count) {
    return 'Bookmarked Questions ($count)';
  }

  @override
  String get learningAcrossClasses => 'Across GW & Category B';

  @override
  String learningFilteredByTopic(String topic) {
    return 'Filtered by topic: $topic';
  }

  @override
  String learningCategoryQuestionsHeader(String code) {
    return 'Category $code Questions';
  }

  @override
  String learningQuestionsCountBadge(int count) {
    return '$count questions';
  }

  @override
  String get learningNoQuestionsFilter =>
      'No questions match the current filter';

  @override
  String learningPaginationLabel(
    int page,
    int totalPages,
    int start,
    int end,
    int total,
  ) {
    return 'Page $page of $totalPages ($start–$end of $total)';
  }

  @override
  String get learningMultiBadge => 'Multi';

  @override
  String get learningSingleBadge => 'Single';

  @override
  String get learningStatusReviewed => 'Reviewed';

  @override
  String get learningStatusInProgress => 'In Progress';

  @override
  String get learningStatusViewed => 'Viewed';

  @override
  String get learningFailedLoadQuestions => 'Failed to load catalog questions';

  @override
  String get learningFailedLoadUnits => 'Failed to load learning units';

  @override
  String learningExamReadyBadge(int ready, int total) {
    return '$ready / $total Exam-ready';
  }

  @override
  String get learningPhaseStartUp => 'Start-up phase';

  @override
  String get learningPhaseInProgress => 'In progress';

  @override
  String get learningPhaseNearlyReady => 'Nearly ready';

  @override
  String get learningPhaseExamReady => 'Exam-ready';

  @override
  String questionTitle(int number) {
    return 'Question #$number';
  }

  @override
  String questionNotFoundTitle(int number) {
    return 'Question #$number not found';
  }

  @override
  String get questionNotFoundSubtitle =>
      'Please verify the question number or select another topic in the catalog.';

  @override
  String get questionErrorLoading => 'Error loading question';

  @override
  String get questionMultipleChoice => 'Multiple Choice';

  @override
  String get questionSingleChoice => 'Single Choice';

  @override
  String get questionReviewedBadge => 'Reviewed ✓';

  @override
  String get questionMarkAsReviewed => 'Mark as reviewed';

  @override
  String questionTopicLabel(int id, String topic) {
    return 'Topic $id: $topic';
  }

  @override
  String get questionTranslatingOnDevice => 'Translating question...';

  @override
  String get questionAiTranslationBadge => 'AI Translation';

  @override
  String get questionShowTranslationEn => 'Show Translation (EN)';

  @override
  String get questionShowOriginalDe => 'Show Original (DE)';

  @override
  String get questionEnglishUnavailableWarning =>
      'English translation unavailable for this question · Showing original German';

  @override
  String get questionImageUnavailable => 'Image illustration unavailable';

  @override
  String get questionSelectAllCorrect => 'Select all correct options:';

  @override
  String get questionSelectSingleCorrect => 'Select the correct option:';

  @override
  String questionSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get questionUnknownModeNotice =>
      'Notice: Question selection mode is unverified. Options cannot be selected.';

  @override
  String get questionCorrectAnswerLabel => 'Correct answer';

  @override
  String get questionIncorrectSelectionLabel => 'Your selection (incorrect)';

  @override
  String get questionResultCorrectTitle => 'Correct! Well done.';

  @override
  String get questionResultIncorrectTitle => 'Incorrect answer';

  @override
  String get questionMultipleHint =>
      'Review the green highlighted options. In Austria, all correct options must be selected with no incorrect choices.';

  @override
  String get questionSingleHint =>
      'Review the correct option highlighted in green above.';

  @override
  String get questionTryAgain => 'Try Again';

  @override
  String get questionChecking => 'Checking...';

  @override
  String get questionCheckAnswer => 'Check Answer';

  @override
  String get questionResetSelections => 'Reset selections';

  @override
  String get questionPracticeNotice =>
      'Notice: Question answering, answer selection, and interactive practice are enabled. Answer verification checks options against the official answer keys, and your study progress is saved automatically.';

  @override
  String get questionErrUnauthorized =>
      'Authentication required or session expired. Please sign in again.';

  @override
  String get questionErrKeyNotFound =>
      'Verification is temporarily unavailable for this question.';

  @override
  String get questionErrNetwork =>
      'Cannot connect to server. Please check your internet connection.';

  @override
  String get questionErrVerification =>
      'Could not verify answer. Please check your internet connection.';

  @override
  String get preCheckOfficialBadge => 'OFFICIAL POWERDRIVE EXAM';

  @override
  String get preCheckTitle => 'Start preliminary check';

  @override
  String get preCheckSubtitle =>
      'Choose one or more examination classes to begin your preliminary driving theory test.';

  @override
  String get preCheckAvailableClasses => 'Available Driving Classes';

  @override
  String get preCheckUnableLoadClasses => 'Unable to load examination classes';

  @override
  String preCheckClassItemTitle(String code, int count) {
    return '$code — $count questions';
  }

  @override
  String get preCheckClassGwDesc =>
      'Grundwissen (General Knowledge - 1,041 Questions)';

  @override
  String get preCheckClassBDesc => 'Klasse B (Passenger Car - 374 Questions)';

  @override
  String preCheckTotalQuestions(int count) {
    return 'Total: $count questions including bonus questions';
  }

  @override
  String get preCheckSelectAtLeastOne => 'Select at least one class above';

  @override
  String preCheckSelectedClasses(String classes) {
    return 'Selected: $classes';
  }

  @override
  String get preCheckBonusNote =>
      'Note: Official combined GW + B examination rules apply automatically when multiple classes are selected.';

  @override
  String get examSessionTitle => 'Preliminary Examination';

  @override
  String get examExitDialogTitle => 'Exit Examination?';

  @override
  String get examExitDialogMessage =>
      'Your current answers in this examination session will not be saved.';

  @override
  String get examContinueButton => 'Continue Exam';

  @override
  String get examExitButton => 'Exit';

  @override
  String get examFinishDialogTitle => 'Finish Examination';

  @override
  String examFinishDialogUnanswered(int answered, int total, int unanswered) {
    return 'You have answered $answered of $total questions.\n\n$unanswered questions remain unanswered. Are you sure you want to finish and submit your exam?';
  }

  @override
  String examFinishDialogAllAnswered(int total) {
    return 'You have answered all $total questions. Are you ready to submit your assessment?';
  }

  @override
  String get examReviewQuestionsButton => 'Review Questions';

  @override
  String get examFinishAndSubmitButton => 'Finish & Submit';

  @override
  String get examSubmissionFailed =>
      'Submission failed. Please check your connection and try again.';

  @override
  String get examNoQuestionsAvailable =>
      'No examination questions available for the selected classes.';

  @override
  String get examReturnButton => 'Return';

  @override
  String get examGoBackButton => 'Go Back';

  @override
  String get examDemoBanner => 'Preliminary Examination · Timed Assessment';

  @override
  String get examTimeExpiredSubmitting =>
      'Time is up! Submitting your examination...';

  @override
  String get examAutoSubmittedBadge =>
      'Automatically submitted when the 30-minute timer ended';

  @override
  String examCounter(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get examSelectAllCorrectAnswers => 'Select all correct answers:';

  @override
  String get examSelectSingleCorrectAnswer => 'Select the correct answer:';

  @override
  String get examDiagramTitle => 'Driving Theory Situation';

  @override
  String examDiagramSubtitle(String code) {
    return 'Road traffic situation in Austria (Class $code)';
  }

  @override
  String get examAuthRequiredError =>
      'You must be signed in to submit an examination.';

  @override
  String get examNetworkError =>
      'Network error: Could not reach the examination server. Please check your internet connection.';

  @override
  String get examResultTitle => 'Exam Assessment Result';

  @override
  String get examResultCompletedHeadline => 'Preliminary Check Completed!';

  @override
  String get examResultSummarySubtitle =>
      'Here is your examination assessment summary.';

  @override
  String get examResultDisclaimer =>
      'ASSESSMENT NOTICE: Practice mode follows official Austrian difficulty point rules. Official exam approval remains subject to licensed authority testing.';

  @override
  String get examResultScoreLabel => 'ASSESSMENT SCORE';

  @override
  String get examResultPendingReview => 'PENDING REVIEW';

  @override
  String get examResultStatusPending => 'Pending Review (Ungraded)';

  @override
  String get examResultStatusPassed => 'Passed';

  @override
  String get examResultStatusFailed => 'Failed';

  @override
  String get examResultCorrect => 'Correct';

  @override
  String get examResultPoints => 'Points';

  @override
  String get examResultTotalQuestions => 'Total Questions';

  @override
  String get examResultClasses => 'Classes';

  @override
  String get examResultReturnDashboard => 'Return to Dashboard';

  @override
  String get examResultViewHistory => 'View Exam History';

  @override
  String get examResultStartAnother => 'Start Another Preliminary Check';

  @override
  String examMistakesSectionTitle(int count) {
    return 'Review Mistakes ($count)';
  }

  @override
  String get examMistakesSubtitle =>
      'Review incorrect or unanswered questions below and tap to inspect the correct answer.';

  @override
  String get examNoMistakesTitle => 'Perfect score — no mistakes!';

  @override
  String get examNoMistakesSubtitle =>
      'You answered every question in this preliminary examination correctly.';

  @override
  String get examOutcomeIncorrectBadge => 'Incorrect';

  @override
  String get examOutcomeUnansweredBadge => 'Unanswered';

  @override
  String get examYourAnswerLabel => 'Your answer';

  @override
  String get examNoOptionSelected => 'No answer selected';

  @override
  String get examCheckCorrectAnswer => 'Show Correct Answer';

  @override
  String get examCorrectAnswerHeading => 'Correct answer';

  @override
  String get examLoadingCorrectAnswer => 'Loading answer...';

  @override
  String get examCorrectAnswerUnavailable =>
      'Could not load the answer right now. Please check your connection.';

  @override
  String get examOpenQuestionDetail => 'Open Question';

  @override
  String get examHistoryTitle => 'Your preliminary exams';

  @override
  String examHistoryFailedLoad(String error) {
    return 'Failed to load exam history: $error';
  }

  @override
  String get examHistoryLiveBadge => 'VERIFIED EXAM HISTORY · SYNCED';

  @override
  String get examHistoryMockBadge =>
      'AUDIT STATISTICS · HISTORICAL ATTEMPTS (DEMO)';

  @override
  String get examHistoryHeader => 'Preliminary Audits';

  @override
  String examHistoryTotalTaken(int count) {
    return 'Total examinations taken: $count';
  }

  @override
  String get examHistoryStartNew => 'Start new preliminary check';

  @override
  String get examHistoryTrendTitle => 'Performance Trend';

  @override
  String get examHistoryScoreProgression => 'Score Progression (%)';

  @override
  String get examHistoryTarget => 'Target: 80%';

  @override
  String get examHistorySectionTitle => 'Examination History';

  @override
  String examHistoryPointsOf(int scored, int total) {
    return '$scored points of $total';
  }

  @override
  String get examHistoryEmptyTitle => 'No preliminary exams taken yet';

  @override
  String get examHistoryEmptySubtitle =>
      'Complete a preliminary check to record your progress and track performance trends.';

  @override
  String get examHistoryTakeFirst => 'Take First Preliminary Check';

  @override
  String get progressLiveBadge => 'LIVE AUSTRIAN LEARNING ACTIVITY · SYNCED';

  @override
  String get progressOfflineCachedBadge =>
      'OFFLINE MODE · SHOWING CACHED DATA (MAY BE OUTDATED)';

  @override
  String get progressDemoBadge => 'DEVELOPMENT PREVIEW · DEMO MODE';

  @override
  String get progressTitle => 'Learning progress';

  @override
  String get progressLiveSubtitle =>
      'Real-time overview of your question study progress, verified answer accuracy, topic completion, and exam results.';

  @override
  String get progressDemoSubtitle =>
      'Track your overall learning statistics, Leitner box distribution, and individual topic progress.';

  @override
  String get progressFailedLoad => 'Failed to load learning progress';

  @override
  String get progressFailedDemoLoad => 'Failed to load learning analytics';

  @override
  String get progressMetricAttempted => 'ATTEMPTED';

  @override
  String get progressMetricAttemptedSub => 'Questions Answered';

  @override
  String get progressMetricViewed => 'VIEWED';

  @override
  String get progressMetricViewedSub => 'Questions Opened';

  @override
  String get progressMetricReviewed => 'REVIEWED';

  @override
  String get progressMetricReviewedSub => 'Marked Reviewed';

  @override
  String get progressMetricInProgress => 'IN PROGRESS';

  @override
  String get progressMetricInProgressSub => 'Options Selected';

  @override
  String get progressMetricAvailable => 'AVAILABLE';

  @override
  String get progressMetricAvailableSub => 'Total Questions';

  @override
  String get progressAccuracyCardTitle => 'Verified Answer Accuracy';

  @override
  String get progressAccuracyNoGraded =>
      'No graded practice or exam answers recorded yet';

  @override
  String get progressCorrectLabel => 'Correct';

  @override
  String get progressIncorrectLabel => 'Incorrect';

  @override
  String get progressAccuracyLabel => 'Accuracy';

  @override
  String get progressStreakLabel => 'Study Streak';

  @override
  String progressStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String get progressModuleBreakdownTitle => 'Progress by Category';

  @override
  String get progressCategoryGw => 'General Knowledge';

  @override
  String get progressCategoryB => 'Passenger Car';

  @override
  String get progressBookmarksLabel => 'Bookmarked Questions';

  @override
  String progressBookmarksSaved(int count) {
    return '$count saved';
  }

  @override
  String get progressTopicsCompletionTitle => 'Topic-wise Progress';

  @override
  String progressCompletedTopicsSummary(int completed, int total) {
    return '$completed of $total topics completed';
  }

  @override
  String get progressTopicCompletedBadge => 'Completed';

  @override
  String get progressNoTopicsLive =>
      'Topic breakdown will appear once catalog questions are loaded.';

  @override
  String get progressLatestExamTitle => 'Latest Examination Result';

  @override
  String progressExamSummaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count examinations taken',
      one: '1 examination taken',
      zero: 'No exams taken yet',
    );
    return '$_temp0';
  }

  @override
  String get progressViewAllExams => 'All Exam History';

  @override
  String get progressNoExamsYet =>
      'No preliminary exams recorded yet. Take a preliminary check to track exam scores.';

  @override
  String get progressRecentActivityTitle => 'Recent Practice Activity';

  @override
  String get progressEmptyRecentTitle => 'No recent practice activity';

  @override
  String get progressEmptyRecentSubtitle =>
      'Questions you open or check in the Learning tab will appear here.';

  @override
  String get progressStatusCorrectBadge => 'Correct';

  @override
  String get progressStatusIncorrectBadge => 'Incorrect';

  @override
  String get progressDemoOverallStats => 'Overall Learning Statistics';

  @override
  String get progressDemoQuestionsStudied => 'STUDIED';

  @override
  String get progressDemoQuestionsAnswered => 'Questions answered';

  @override
  String get progressDemoLevel => 'LEVEL';

  @override
  String get progressDemoMilestoneRank => 'Milestone rank';

  @override
  String get progressDemoReadyToBegin =>
      'Ready to begin? Practice questions in the Learning tab to build up your knowledge rank.';

  @override
  String get progressDemoPerTopic => 'Progress per topic';

  @override
  String get progressDemoNoTopicAnalytics => 'No topic analytics available';

  @override
  String get progressChartTitle => 'Distribution by subject level';

  @override
  String get progressChartSubtitle =>
      'Leitner distribution across study boxes (Fach 0 – 3)';

  @override
  String get progressChartFootnote =>
      'Note: Distribution percentages reflect current demo telemetry.';

  @override
  String get progressFach0Desc => 'New / not correct';

  @override
  String get progressFach1Desc => '1x correct';

  @override
  String get progressFach2Desc => '2x in a row';

  @override
  String get progressFach3Desc => 'Ready for exam';

  @override
  String progressTopicAnswered(int answered, int total) {
    return 'Answered: $answered / $total';
  }

  @override
  String progressTopicExamReady(int count) {
    return 'Exam ready: $count';
  }

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileDemoModeBadge => 'Offline Demo Mode';

  @override
  String get profileCloudSyncedBadge => 'Active · Synced';

  @override
  String get profileStatsTitle => 'Learning Statistics (Verified)';

  @override
  String get profileStatsSubtitle =>
      'Your recorded learning progress and preliminary exam results.';

  @override
  String get profileMetricViewed => 'Viewed';

  @override
  String get profileMetricReviewed => 'Reviewed';

  @override
  String get profileMetricBookmarked => 'Bookmarked';

  @override
  String get profileMetricPreExams => 'Preliminary Exams';

  @override
  String profileMetricOfQuestions(int total) {
    return 'of $total questions';
  }

  @override
  String profileMetricGwBBreakdown(int gw, int b) {
    return 'GW: $gw | B: $b';
  }

  @override
  String get profileMetricSavedReview => 'Saved for review';

  @override
  String profileMetricBestScore(String percent) {
    return 'Best: $percent%';
  }

  @override
  String get profileMetricNoExams => 'No exam taken yet';

  @override
  String get profileSettingsSectionTitle => 'Settings & Options';

  @override
  String get profileActionEditTitle => 'Edit Profile';

  @override
  String get profileActionEditSubtitle =>
      'Update display name and account info';

  @override
  String get profileActionLangTitle => 'Exam Language';

  @override
  String get profileActionSettingsTitle => 'App Settings';

  @override
  String get profileActionSettingsSubtitle => 'Language, app info, and legal';

  @override
  String get profileActionHelpTitle => 'Help & Driving School Support';

  @override
  String get profileActionHelpSubtitle => 'Exam rules and support';

  @override
  String get profileActionAboutTitle => 'About Powerdrive';

  @override
  String get profileActionAboutSubtitle => 'Version 1.0.0 (BMK Syllabus)';

  @override
  String get profileActionPrivacyTitle => 'Privacy Policy';

  @override
  String get profileActionPrivacySubtitle =>
      'GDPR and data protection at Powerdrive';

  @override
  String get profileActionTermsTitle => 'Terms of Service';

  @override
  String get profileActionTermsSubtitle => 'Legal conditions for learners';

  @override
  String get profileLogoutButton => 'Log out';

  @override
  String get profileLogoutDialogTitle => 'Log out';

  @override
  String get profileLogoutDialogMessage =>
      'Are you sure you want to log out of your Powerdrive account?';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get editProfileSectionTitle => 'Update Account Details';

  @override
  String get editProfileNameHint => 'e.g. Max Mustermann';

  @override
  String get editProfileNameRequired => 'Please enter your name.';

  @override
  String get editProfileNameTooShort =>
      'Name must be at least 2 characters long.';

  @override
  String get editProfileNameTooLong => 'Name must not exceed 50 characters.';

  @override
  String get editProfileEmailHelper =>
      'Email is your fixed sign-in identity and cannot be changed here.';

  @override
  String get editProfileSyncNotice =>
      'Changes are saved automatically to your Powerdrive profile.';

  @override
  String get editProfileSaveButton => 'Save Changes';

  @override
  String get editProfileSuccess => 'Profile updated successfully.';

  @override
  String editProfileError(String error) {
    return 'Error updating profile: $error';
  }

  @override
  String get settingsTitle => 'App Settings';

  @override
  String get settingsSectionLanguage => 'Language & Localization';

  @override
  String get settingsSectionAppInfo => 'App Information';

  @override
  String get settingsDiagVersionLabel => 'App Version';

  @override
  String get settingsDiagVersionValue => '1.0.0';

  @override
  String get settingsDiagCurriculumLabel => 'Driving Syllabus';

  @override
  String get settingsDiagCurriculumValue => 'Austria BMK (Classes GW & B)';

  @override
  String get settingsSectionInfoLegal => 'Information & Legal';

  @override
  String get settingsPrivacyAdChoices => 'Privacy & Ad Choices';

  @override
  String get settingsPrivacyAdChoicesSubtitle =>
      'Manage EU GDPR ad consent preferences';

  @override
  String get settingsTermsShort => 'Terms of Service';

  @override
  String get languageScreenTitle => 'Language / Sprache';

  @override
  String get languageSelectTitle => 'Select Exam Language';

  @override
  String get languageSelectSubtitle =>
      'Choose your preferred language for practice questions and the user interface.';

  @override
  String get languageGermanTitle => 'Deutsch';

  @override
  String get languageGermanBadge => 'Complete (100%)';

  @override
  String get languageGermanSubtitle =>
      'Official Austrian driving license syllabus (BMK)';

  @override
  String get languageEnglishTitle => 'English';

  @override
  String get languageEnglishBadge => 'Verified + On-Device AI';

  @override
  String get languageEnglishSubtitle =>
      'Verified English (GW 1 & 2) + On-device AI translation for remaining questions';

  @override
  String get languageNoticeTitle => 'Important Syllabus Notice';

  @override
  String get languageNoticeBody =>
      'The official Austrian BMK question catalogue is authored in German. Verified English translations are provided for GW Topics 1 & 2, and remaining German-only questions are translated automatically on your device with an option to view the original German text anytime.';

  @override
  String get languageConfirmButton => 'Confirm Selection';

  @override
  String languageChangedSnackbar(String language) {
    return 'Language set to $language.';
  }

  @override
  String get helpTitle => 'Help & Support';

  @override
  String get helpDeskTitle => 'Powerdrive Support Desk';

  @override
  String get helpDeskSubtitle => 'Official Driving School & Technical Support';

  @override
  String get helpContactEmailLabel => 'Support Email';

  @override
  String get helpContactDeveloperLabel => 'Developer';

  @override
  String get helpContactResponseLabel => 'Response Time';

  @override
  String get helpContactResponseValue => '24 to 48 business hours';

  @override
  String get helpExamRulesTitle => 'Driving Exam Rules in Austria';

  @override
  String get helpExamRulesHeader => 'Official PC Exam Structure';

  @override
  String get helpExamRulesBody =>
      '• Passing threshold: At least 80% of total points per module.\n• Time limit: Maximum 30 to 45 minutes per exam section.\n• Multiple-Choice: Up to 4 answers per question, 1 to 4 can be correct.\n• Core & Supplementary Questions: Incorrect core questions exclude follow-up questions.';

  @override
  String get helpLinkPrivacy => 'Privacy Policy';

  @override
  String get helpLinkTerms => 'Terms of Service';

  @override
  String get aboutTitle => 'About Powerdrive';

  @override
  String get aboutSubtitle =>
      'Official Austrian Driving License Exam Preparation';

  @override
  String get aboutVersionBadge => 'Version 1.0.0';

  @override
  String get aboutSyllabusTitle => 'Official Exam Syllabus';

  @override
  String get aboutSyllabusBody =>
      'The question catalogue is based on guidelines from the Austrian Federal Ministry for Climate Action, Environment, Energy, Mobility, Innovation and Technology (BMK) for license classes Grundwissen (GW) and Passenger Cars (B).';

  @override
  String get aboutPublisherTitle => 'Publisher & Development';

  @override
  String get aboutCompanyLabel => 'Company';

  @override
  String get aboutContactLabel => 'Contact';

  @override
  String get aboutLinkPrivacy => 'Privacy';

  @override
  String get aboutLinkTerms => 'Terms';

  @override
  String get aboutLinkSupport => 'Support';

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalTermsTitle => 'Terms of Service';

  @override
  String get legalPrivacyHeader => 'Privacy at Powerdrive';

  @override
  String get legalTermsHeader => 'General Terms and Conditions';

  @override
  String get legalUpdatedDate =>
      'Effective: November 24, 2026 · Arshina IoT Solutions';

  @override
  String get legalPrivacySec1Title => '1. Controller and Scope';

  @override
  String get legalPrivacySec1Body =>
      'This Privacy Policy applies to the mobile application \"Powerdrive Learning\", operated by Arshina IoT Solutions.\n\nWe process personal data strictly in accordance with statutory regulations (GDPR, DSG, TKG).';

  @override
  String get legalPrivacySec2Title => '2. Collected Data & Purposes';

  @override
  String get legalPrivacySec2Body =>
      '• Account & Sign-In:\nYour email address and sign-in credentials are used solely for secure account authentication.\n\n• Learning Progress & Exam Results:\nYour practiced questions, bookmarks, and preliminary exam results are saved to track your study progress across sessions.\n\n• Advertising (Google AdMob):\nFree accounts display Google AdMob banner and interstitial ads. In EEA regions, ad personalization requires your explicit GDPR consent, which you can update anytime in App Settings.';

  @override
  String get legalPrivacySec3Title => '3. Infrastructure & Security';

  @override
  String get legalPrivacySec3Body =>
      'All communication between the app and our servers is encrypted using modern TLS/HTTPS security standards.';

  @override
  String get legalPrivacySec4Title => '4. Your Rights (GDPR)';

  @override
  String get legalPrivacySec4Body =>
      'You have the right to access, rectification, erasure, restriction of processing, and data portability. To delete your account or data, contact info@arishnaiotsolutions.com.';

  @override
  String get legalPrivacySec5Title => '5. Data Protection Contact';

  @override
  String get legalPrivacySec5Body =>
      'Arshina IoT Solutions\nSupport Email: info@arishnaiotsolutions.com\nResponse Time: Within 24 to 48 business hours.';

  @override
  String get legalTermsSec1Title => '1. Scope & Subject Matter';

  @override
  String get legalTermsSec1Body =>
      'These Terms of Service govern the use of \"Powerdrive Learning\". The app supports theoretical preparation for the official Austrian driving license examination (Classes GW and B).';

  @override
  String get legalTermsSec2Title => '2. Usage Rights & Copyright';

  @override
  String get legalTermsSec2Body =>
      'The official question catalogue and exam questions are subject to specifications of the Austrian Federal Ministry (BMK). All software components, UI designs, and media assets are protected by copyright.';

  @override
  String get legalTermsSec3Title => '3. User Account & Obligations';

  @override
  String get legalTermsSec3Body =>
      'Users must keep login credentials confidential and must not grant unauthorized third-party access. Each account is intended for one individual learner.';

  @override
  String get legalTermsSec4Title => '4. Disclaimer for Exam Outcomes';

  @override
  String get legalTermsSec4Body =>
      'Powerdrive Learning offers a structured learning and preliminary examination system. Passing practice exercises or preliminary checks in the app does not guarantee passing the official computer examination at the competent authority.';

  @override
  String get legalTermsSec5Title => '5. Changes & Contact';

  @override
  String get legalTermsSec5Body =>
      'Arshina IoT Solutions reserves the right to update these terms as needed. Inquiries may be directed to info@arishnaiotsolutions.com.';
}
