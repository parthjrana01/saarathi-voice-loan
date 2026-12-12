import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/activity/data/activity_repository_impl.dart';
import '../../features/activity/domain/activity.dart';
import '../../features/auth/presentation/login_cubit.dart';
import '../../features/auth/presentation/profile_setup_cubit.dart';
import '../../features/documents/data/document_repository_impl.dart';
import '../../features/documents/data/image_picker_photo_source.dart';
import '../../features/documents/domain/document.dart';
import '../../features/documents/domain/photo_source.dart';
import '../../features/evaluator/domain/watch_queue.dart';
import '../../features/evaluator/presentation/queue_cubit.dart';
import '../../features/home/presentation/home_cubit.dart';
import '../../features/home/presentation/my_loans_cubit.dart';
import '../../features/journey/data/answer_repository_impl.dart';
import '../../features/journey/data/application_repository_impl.dart';
import '../../features/journey/data/question_config_loader.dart';
import '../../features/journey/domain/entities/loan_config.dart';
import '../../features/journey/domain/repositories/answer_repository.dart';
import '../../features/journey/domain/repositories/application_repository.dart';
import '../../features/journey/domain/usecases/journey_snapshot.dart';
import '../../features/journey/domain/usecases/start_application.dart';
import '../../features/journey/domain/usecases/sync_section_progress.dart';
import '../../features/journey/domain/usecases/transition_application.dart';
import '../../features/session/data/user_repository_impl.dart';
import '../../features/session/domain/repositories/user_repository.dart';
import '../../features/session/presentation/session_cubit.dart';
import '../../features/voice/data/audio_file_store_impl.dart';
import '../../features/voice/data/record_audio_capture.dart';
import '../../features/voice/data/sarvam_client.dart';
import '../../features/voice/data/sarvam_key_store.dart';
import '../../features/voice/domain/voice.dart';
import '../../features/voice/domain/voice_answer_coordinator.dart';
import '../audio/guide_audio_player.dart';
import '../db/app_database.dart';
import '../notifications/application_alerts.dart';
import '../notifications/notification_service.dart';
import '../router/app_router.dart';
import '../router/journey_guard.dart';
import '../router/notification_opener.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Singletons
  sl.registerSingleton<AppDatabase>(AppDatabase());
  final loader = QuestionConfigLoader();
  sl.registerSingleton<QuestionConfigLoader>(loader);
  sl.registerSingleton<LoanConfig>(await loader.load('education'));

  // Repositories
  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));
  sl.registerLazySingleton<SessionRepository>(() => SessionRepositoryImpl(sl()));
  sl.registerLazySingleton<ApplicationRepository>(() => ApplicationRepositoryImpl(sl()));
  sl.registerLazySingleton<AnswerRepository>(() => AnswerRepositoryImpl(sl()));
  sl.registerLazySingleton<DocumentRepository>(() => DocumentRepositoryImpl(sl()));
  sl.registerLazySingleton<ActivityRepository>(() => ActivityRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => WatchJourney(sl(), sl(), sl()));
  sl.registerLazySingleton(() => SyncSectionProgress(sl(), sl(), sl()));
  sl.registerLazySingleton(() => TransitionApplication(sl(), sl(), sl()));
  sl.registerLazySingleton(() => StartApplication(sl(), sl()));
  sl.registerLazySingleton(() => WatchQueue(sl(), sl(), sl(), sl()));

  sl.registerLazySingleton<PhotoSource>(ImagePickerPhotoSource.new);

  // Notifications
  sl.registerSingleton(NotificationService());
  sl.registerLazySingleton(() => ApplicationAlerts(sl(), sl(), sl(), sl(), sl()));
  sl<TransitionApplication>().addListener(sl<ApplicationAlerts>().onTransition);

  // Voice
  final keys = SarvamKeyStore(const FlutterSecureStorage());
  await keys.restore();
  sl.registerSingleton<SpeechKeyStore>(keys);
  sl.registerSingleton<SpeechToText>(SarvamClient(sl()));
  sl.registerSingleton<AudioCapture>(RecordAudioCapture());
  sl.registerSingleton<AudioFileStore>(AudioFileStoreImpl());
  sl.registerSingleton(VoiceAnswerCoordinator(sl(), sl(), sl(), sl()));
  final guide = GuideAudioPlayer();
  await guide.load();
  sl.registerSingleton(guide);

  // Global state and navigation
  sl.registerSingleton<SessionCubit>(SessionCubit(sl(), sl()));
  sl.registerLazySingleton(() => JourneyGuard(sl(), sl(), sl()));
  sl.registerSingleton<AppRouter>(AppRouter(sl()));
  sl.registerLazySingleton(() => NotificationOpener(sl(), sl(), sl(), sl()));
  sl<NotificationService>().onOpen = (appId) => sl<NotificationOpener>().open(appId);

  // Screen cubits
  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => ProfileSetupCubit(sl(), sl()));
  sl.registerFactory(() => HomeCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerFactory(() => MyLoansCubit(sl(), sl(), sl()));
  sl.registerFactory(() => EvaluatorQueueCubit(sl()));
}
