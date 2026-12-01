import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/presentation/about_screen.dart';
import '../../features/authentication/presentation/auth_providers.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/exam_history/domain/exam_attempt.dart';
import '../../features/exam_history/presentation/exam_history_screen.dart';
import '../../features/learning/domain/question.dart';
import '../../features/learning/presentation/learning_screen.dart';
import '../../features/learning/presentation/question_detail_screen.dart';
import '../../features/legal/presentation/legal_document_screen.dart';
import '../../features/localization/presentation/language_selection_screen.dart';
import '../../features/navigation/presentation/main_scaffold_shell.dart';
import '../../features/preliminary_check/presentation/exam_result_screen.dart';
import '../../features/preliminary_check/presentation/exam_session_screen.dart';
import '../../features/preliminary_check/presentation/preliminary_check_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/support/presentation/help_support_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final GlobalKey<NavigatorState> _dashboardNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'dashboardNav');
final GlobalKey<NavigatorState> _learningNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'learningNav');
final GlobalKey<NavigatorState> _preliminaryNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'preliminaryNav');
final GlobalKey<NavigatorState> _progressNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'progressNav');

/// Listenable bridge notifying GoRouter whenever the auth state changes.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(currentUserProvider, (prev, next) => notifyListeners());
  }

  final Ref _ref;
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final routerNotifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: routerNotifier,
    redirect: (context, state) {
      final userAsync = ref.read(currentUserProvider);

      // Do not redirect while session is actively loading
      if (userAsync.isLoading) return null;

      final isAuth = userAsync.asData?.value != null;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';
      final isPublicRoute =
          isAuthRoute ||
          location.startsWith('/legal/') ||
          location == '/about' ||
          location == '/help' ||
          location == '/settings/language';

      // Unauthenticated users attempting to access protected screens
      if (!isAuth && !isPublicRoute) {
        return '/login';
      }

      // Authenticated users trying to access login/register screens
      if (isAuth && isAuthRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffoldShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _learningNavigatorKey,
            routes: [
              GoRoute(
                path: '/learning',
                name: 'learning',
                builder: (context, state) => const LearningScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _preliminaryNavigatorKey,
            routes: [
              GoRoute(
                path: '/preliminary-check',
                name: 'preliminary-check',
                builder: (context, state) => const PreliminaryCheckScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _progressNavigatorKey,
            routes: [
              GoRoute(
                path: '/progress',
                name: 'progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/exam-history',
        name: 'exam-history',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ExamHistoryScreen(),
      ),
      GoRoute(
        path: '/exam-session',
        name: 'exam-session',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ExamSessionScreen(),
      ),
      GoRoute(
        path: '/exam-result',
        name: 'exam-result',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final attempt = state.extra is ExamAttempt
              ? state.extra as ExamAttempt
              : ExamAttempt(
                  id: 'fallback_attempt',
                  dateTime: DateTime.now(),
                  selectedClasses: const ['GW'],
                  totalQuestions: 0,
                  pointsScored: 0,
                  scorePercentage: 0.0,
                  isPassed: false,
                  statusLabel: 'Demonstration',
                );
          return ExamResultScreen(attempt: attempt);
        },
      ),
      GoRoute(
        path: '/learning/question/:questionNumber',
        name: 'question-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final numberStr = state.pathParameters['questionNumber'] ?? '0';
          final questionNumber = int.tryParse(numberStr) ?? 0;
          final extra = state.extra;
          final Question? question = extra is Question ? extra : null;
          final String? questionId = extra is String
              ? extra
              : state.uri.queryParameters['id'];
          return QuestionDetailScreen(
            questionNumber: questionNumber,
            questionId: questionId,
            initialQuestion: question,
          );
        },
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'profile-edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/language',
        name: 'settings-language',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: '/help',
        name: 'help',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/legal/privacy',
        name: 'legal-privacy',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LegalDocumentScreen(
          documentType: LegalDocumentType.privacy,
        ),
      ),
      GoRoute(
        path: '/legal/terms',
        name: 'legal-terms',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LegalDocumentScreen(
          documentType: LegalDocumentType.terms,
        ),
      ),
    ],
  );
});
