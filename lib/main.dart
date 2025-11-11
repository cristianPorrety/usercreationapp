import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:usercreation_app/presentation/cubit/user_detail/user_detail_cubit.dart';
import 'package:usercreation_app/presentation/cubit/user_form/user_form_cubit.dart';
import 'firebase_options.dart';
import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/data_sources/local/database.dart';
import 'data/data_sources/remote/firebase_storage_service.dart';
import 'data/repository_impl/user_repository_impl.dart';
import 'domain/repository/user_repository.dart';
import 'domain/uses_cases/create_user.dart';
import 'domain/uses_cases/delete_user.dart';
import 'domain/uses_cases/get_users.dart';
import 'domain/uses_cases/update_user.dart';
import 'domain/uses_cases/upload_profile_photo.dart';
import 'presentation/cubit/create_user/create_user_cubit.dart';
import 'presentation/cubit/home/home_cubit.dart';
import 'presentation/cubit/settings/settings_cubit.dart';
import 'presentation/cubit/settings/settings_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize database
  final database = AppDatabase();
  
  // Initialize services
  final storageService = FirebaseStorageService();
  
  // Initialize repository
  final userRepository = UserRepositoryImpl(
    database: database,
    storageService: storageService,
  );
  
  runApp(MyApp(userRepository: userRepository));
}

class MyApp extends StatelessWidget {
  final UserRepository userRepository;

  const MyApp({super.key, required this.userRepository});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<UserRepository>.value(value: userRepository),
        RepositoryProvider<CreateUser>(
          create: (context) => CreateUser(userRepository),
        ),
        RepositoryProvider<GetUsers>(
          create: (context) => GetUsers(userRepository),
        ),
        RepositoryProvider<UpdateUser>(
          create: (context) => UpdateUser(userRepository),
        ),
        RepositoryProvider<DeleteUser>(
          create: (context) => DeleteUser(userRepository),
        ),
        RepositoryProvider<UploadProfilePhoto>(
          create: (context) => UploadProfilePhoto(userRepository),
        ),
      ],
      child: CreationUsersApp()
    );
  }
}

class CreationUsersApp extends StatelessWidget {
  const CreationUsersApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SettingsCubit(),
        ),
        BlocProvider(
          create: (context) => HomeCubit(
            getUsers: context.read<GetUsers>(),
            deleteUser: context.read<DeleteUser>(),
          ),
        ),
        BlocProvider(
          create: (context) => CreateUserCubit(
            createUser: context.read<CreateUser>(),
            uploadProfilePhoto: context.read<UploadProfilePhoto>(),
          ),
        ),
        BlocProvider(
          create: (_) => UserDetailCubit(
            updateUser: context.read<UpdateUser>(),
            uploadProfilePhoto: context.read<UploadProfilePhoto>(),
          ),),
        BlocProvider(
          create: (context) => UserFormCubit(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'User Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            locale: state.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('es'),
            ],
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }

}
