import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/l10n/l10n.dart';
import 'core/notifications/notification_service.dart';
import 'core/router/notification_opener.dart';
import 'features/session/presentation/session_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await configureDependencies();
  final session = sl<SessionCubit>();
  await session.restore();
  final l = lookupAppLocalizations(Locale(session.state.language));
  final notifications = sl<NotificationService>();
  await notifications.init(
    updatesName: l.notifChannelUpdates,
    remindersName: l.notifChannelReminders,
  );
  runApp(const SaarathiApp());
  final launchAppId = notifications.takeLaunchAppId();
  if (launchAppId != null) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => sl<NotificationOpener>().open(launchAppId),
    );
  }
}
