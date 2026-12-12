import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/l10n/l10n.dart';
import 'core/notifications/application_alerts.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/session/presentation/session_cubit.dart';
import 'shared/widgets/splash_screen.dart';

class SaarathiApp extends StatefulWidget {
  const SaarathiApp({super.key});

  @override
  State<SaarathiApp> createState() => _SaarathiAppState();
}

/// Also watches the app lifecycle for the draft nudge: scheduled when the
/// borrower leaves the app, cancelled when they come back.
///
/// The splash sits above the router as an overlay for the first cold-start
/// frames, so redirects and notification launches run underneath it.
class _SaarathiAppState extends State<SaarathiApp> with WidgetsBindingObserver {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final alerts = sl<ApplicationAlerts>();
    final session = sl<SessionCubit>().state;
    switch (state) {
      case AppLifecycleState.paused when session.borrowerReady:
        alerts.nudgeForUser(session.user!.id);
      case AppLifecycleState.resumed:
        alerts.cancelNudge();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<SessionCubit>(),
      child: BlocSelector<SessionCubit, SessionState, String>(
        selector: (s) => s.language,
        builder: (context, language) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (c) => c.l10n.appName,
          theme: buildAppTheme(),
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          routerConfig: sl<AppRouter>().router,
          builder: (context, child) => Stack(
            children: [
              ?child,
              if (_showSplash)
                Positioned.fill(
                  child: SplashScreen(onDone: () => setState(() => _showSplash = false)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
