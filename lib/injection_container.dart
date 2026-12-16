import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/dio_client.dart';
import 'core/utils/meta_app_events_service.dart';
import 'core/utils/notification_service.dart';
import 'core/utils/tiktok_app_events_service.dart';
import 'data/dashboard/datasource/dashboard_remote_data_source.dart';
import 'data/dashboard/repositories/dashboard_repository_impl.dart';
import 'domain/dashboard/repositories/dashboard_repository.dart';
import 'presentation/dashboard/bloc/anomaly_bloc.dart';
import 'presentation/dashboard/bloc/campaign_detail_bloc.dart';
import 'presentation/dashboard/bloc/campaigns_bloc.dart';
import 'presentation/dashboard/bloc/summary_bloc.dart';

import 'presentation/dashboard/bloc/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);

  // Core
  final dioClient = DioClient();
  sl.registerLazySingleton(() => dioClient.dio);

  final notificationService = NotificationService();
  await notificationService.init();
  sl.registerLazySingleton(() => notificationService);

  final metaAppEventsService = MetaAppEventsService();
  await metaAppEventsService.init();
  sl.registerLazySingleton(() => metaAppEventsService);

  // Started natively in MainApplication.kt; nothing to initialize here.
  sl.registerLazySingleton(() => TikTokAppEventsService());

  // Data Sources
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(dio: sl()),
  );

  // Repository
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl(),
      sharedPreferences: sl(),
    ),
  );

  // Blocs
  sl.registerLazySingleton(() => ThemeCubit());
  sl.registerFactory(() => CampaignsBloc(repository: sl()));
  sl.registerFactory(() => CampaignDetailBloc(repository: sl()));
  sl.registerFactory(() => SummaryBloc(repository: sl()));
  sl.registerFactory(() => AnomalyBloc(repository: sl(), notificationService: sl()));
}
