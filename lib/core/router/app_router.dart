import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/login_cubit.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_setup_cubit.dart';
import '../../features/auth/presentation/profile_setup_screen.dart';
import '../../features/documents/presentation/documents_cubit.dart';
import '../../features/documents/presentation/documents_screen.dart';
import '../../features/evaluator/presentation/approver_cubit.dart';
import '../../features/evaluator/presentation/approver_screen.dart';
import '../../features/evaluator/presentation/queue_cubit.dart';
import '../../features/evaluator/presentation/queue_screen.dart';
import '../../features/evaluator/presentation/verifier_review_cubit.dart';
import '../../features/evaluator/presentation/verifier_review_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/home/presentation/my_loans_cubit.dart';
import '../../features/home/presentation/my_loans_screen.dart';
import '../../features/journey/domain/entities/application.dart';
import '../../features/journey/domain/entities/loan_config.dart';
import '../../features/journey/domain/repositories/application_repository.dart';
import '../../features/journey/presentation/journey_cubit.dart';
import '../../features/journey/presentation/overview/overview_screen.dart';
import '../../features/journey/presentation/question/question_cubit.dart';
import '../../features/journey/presentation/question/question_screen.dart';
import '../../features/journey/presentation/review/review_cubit.dart';
import '../../features/journey/presentation/review/review_screen.dart';
import '../../features/session/presentation/role_selection_screen.dart';
import '../../features/session/presentation/session_cubit.dart';
import '../di/injection.dart';
import 'journey_guard.dart';

/// Pages come from material_ui, so go_router never builds legacy
/// flutter/material routes.
GoRoute _route(
  String path,
  Widget Function(GoRouterState state) build, {
  GoRouterRedirect? redirect,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  redirect: redirect,
  routes: routes,
  pageBuilder: (_, state) => MaterialPage<void>(key: state.pageKey, child: build(state)),
);

class AppRouter {
  AppRouter(this._session);

  final SessionCubit _session;

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: _SessionListenable(_session),
    redirect: (_, state) => _redirect(state),
    routes: [
      _route('/', (_) => const RoleSelectionScreen()),
      _route(
        '/login',
        (_) => BlocProvider(create: (_) => sl<LoginCubit>(), child: const LoginScreen()),
      ),
      _route(
        '/setup',
        (_) => BlocProvider(
          create: (_) => sl<ProfileSetupCubit>(),
          child: const ProfileSetupScreen(),
        ),
      ),
      _route('/home', (_) => const HomeShell()),
      _route(
        '/loans',
        (_) => BlocProvider(
          create: (_) => sl<MyLoansCubit>()..started(_session.state.user!.id),
          child: const MyLoansScreen(),
        ),
      ),
      _route(
        '/evaluator',
        (_) => BlocProvider(
          create: (_) => sl<EvaluatorQueueCubit>(),
          child: const EvaluatorQueueScreen(),
        ),
        routes: [
          _route(
            'verify/:appId',
            (s) => BlocProvider(
              create: (_) => VerifierReviewCubit(
                appId: _appId(s),
                config: sl(),
                watchJourney: sl(),
                users: sl(),
                activity: sl(),
                apps: sl(),
                answers: sl(),
                transition: sl(),
              ),
              child: const VerifierReviewScreen(),
            ),
            redirect: (_, s) => _evaluatorCanOpen(s, AppStatus.submitted),
          ),
          _route(
            'approve/:appId',
            (s) => BlocProvider(
              create: (_) => ApproverCubit(
                appId: _appId(s),
                config: sl(),
                watchJourney: sl(),
                activity: sl(),
                users: sl(),
                transition: sl(),
              ),
              child: const ApproverScreen(),
            ),
            redirect: (_, s) => _evaluatorCanOpen(s, AppStatus.verified),
          ),
        ],
      ),
      _route(
        '/application/:appId',
        (s) => BlocProvider(
          create: (_) => OverviewCubit(sl(), sl(), _appId(s)),
          child: const OverviewScreen(),
        ),
        redirect: (_, s) => sl<JourneyGuard>().check(s),
        routes: [
          _route(
            'section/:sectionId',
            (s) => BlocProvider(
              create: (_) => QuestionCubit(
                appId: _appId(s),
                config: sl(),
                section: sl<LoanConfig>().section(s.pathParameters['sectionId']!),
                index: int.tryParse(s.uri.queryParameters['q'] ?? '') ?? 0,
                watchJourney: sl(),
                answers: sl(),
                sync: sl(),
                language: () => _session.state.language,
                answerMode: () => _session.state.answerMode,
                capture: sl(),
                voice: sl(),
                keys: sl(),
                guide: sl(),
                alerts: sl(),
              ),
              child: const QuestionScreen(),
            ),
          ),
          _route(
            'documents',
            (s) => BlocProvider(
              create: (_) => DocumentsCubit(
                sl(),
                sl(),
                _appId(s),
                userId: _session.state.user!.id,
                photos: sl(),
                documents: sl(),
                sync: sl(),
              ),
              child: const DocumentsScreen(),
            ),
          ),
          _route(
            'review',
            (s) => BlocProvider(
              create: (_) => ReviewCubit(sl(), sl(), _appId(s), sl()),
              child: const ReviewScreen(),
            ),
          ),
        ],
      ),
    ],
  );

  static String _appId(GoRouterState s) => s.pathParameters['appId']!;

  /// Verifiers open only Submitted applications, approvers only Verified.
  static Future<String?> _evaluatorCanOpen(GoRouterState s, AppStatus status) async {
    final app = await sl<ApplicationRepository>().get(_appId(s));
    return app?.status == status ? null : '/evaluator';
  }

  /// Role and login guards. Route-level guards handle application access.
  String? _redirect(GoRouterState state) {
    final s = _session.state;
    final loc = state.matchedLocation;
    switch (loc) {
      case '/':
        if (s.isEvaluator) return '/evaluator';
        return s.borrowerReady ? '/home' : null;
      case '/login':
        if (!s.isBorrower) return '/';
        return s.user != null ? '/home' : null;
      case '/setup':
        if (s.borrowerReady) return '/home';
        return s.isBorrower && s.pendingMobile != null ? null : '/';
    }
    if (loc.startsWith('/evaluator')) return s.isEvaluator ? null : '/';
    if (!s.isBorrower) return '/';
    if (s.user == null) return '/login';
    return null;
  }
}

class _SessionListenable extends ChangeNotifier {
  _SessionListenable(SessionCubit cubit) {
    _sub = cubit.stream
        .map((s) => (s.role, s.user?.id, s.pendingMobile))
        .distinct()
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
