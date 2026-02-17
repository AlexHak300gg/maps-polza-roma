import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/app_database.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/recycle_points_repository_impl.dart';
import '../data/repositories/notes_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/recycle_points_repository.dart';
import '../domain/repositories/notes_repository.dart';
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/recycle_points/recycle_points_bloc.dart';
import '../presentation/blocs/notes/notes_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Initialize Database
  final database = AppDatabase.instance;
  getIt.registerSingleton<AppDatabase>(database);

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      database: getIt<AppDatabase>(),
      prefs: getIt<SharedPreferences>(),
    ),
  );

  getIt.registerLazySingleton<RecyclePointsRepository>(
    () => RecyclePointsRepositoryImpl(
      database: getIt<AppDatabase>(),
    ),
  );

  getIt.registerLazySingleton<NotesRepository>(
    () => NotesRepositoryImpl(
      database: getIt<AppDatabase>(),
    ),
  );

  // BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerFactory<RecyclePointsBloc>(
    () => RecyclePointsBloc(
      recyclePointsRepository: getIt<RecyclePointsRepository>(),
    ),
  );

  getIt.registerFactory<NotesBloc>(
    () => NotesBloc(
      notesRepository: getIt<NotesRepository>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );
}