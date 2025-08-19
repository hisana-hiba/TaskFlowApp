import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taskmanagementapp/presentation/pages/splash_page.dart';
import 'package:taskmanagementapp/presentation/pages/task_detail_page.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_data_source.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/project_repository_impl.dart';
import 'data/repositories/task_repository_impl.dart';
import 'data/repositories/report_repository_impl.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/repositories/project_repository.dart';
import 'domain/repositories/task_repository.dart';
import 'domain/repositories/report_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/project/project_bloc.dart';
import 'presentation/blocs/task/task_bloc.dart';
import 'presentation/blocs/report/report_bloc.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/projects_page.dart';
import 'presentation/pages/project_detail_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize data source
  final dataSource = LocalDataSource();
  await dataSource.initialize();

  // Create repositories
  final userRepository = UserRepositoryImpl(dataSource: dataSource);
  final projectRepository = ProjectRepositoryImpl(dataSource: dataSource);
  final taskRepository = TaskRepositoryImpl(dataSource: dataSource);
  final reportRepository = ReportRepositoryImpl(
    taskRepository: taskRepository,
    userRepository: userRepository,
  );

  runApp(
    MyApp(
      userRepository: userRepository,
      projectRepository: projectRepository,
      taskRepository: taskRepository,
      reportRepository: reportRepository,
    ),
  );
}

class MyApp extends StatefulWidget {
  final UserRepository userRepository;
  final ProjectRepository projectRepository;
  final TaskRepository taskRepository;
  final ReportRepository reportRepository;

  const MyApp({
    super.key,
    required this.userRepository,
    required this.projectRepository,
    required this.taskRepository,
    required this.reportRepository,
  });

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late final GoRouter _router;
  late final AuthBloc _authBloc;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(userRepository: widget.userRepository);

    _router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(_authBloc.stream),
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(
          path: '/projects',
          builder: (context, state) => const ProjectsPage(),
          routes: [
            GoRoute(
              path: ':projectId',
              builder: (context, state) {
                final projectId = state.pathParameters['projectId']!;
                return ProjectDetailPage(projectId: projectId);
              },
              routes: [
                GoRoute(
                  path: 'tasks/:taskId',
                  builder: (context, state) {
                    final projectId = state.pathParameters['projectId']!;
                    final taskId = state.pathParameters['taskId']!;
                    return TaskDetailPage(projectId: projectId, taskId: taskId);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
      redirect: (context, state) {
        final authState = _authBloc.state;
        final currentLocation = state.matchedLocation;
        final isSplash = currentLocation == '/splash';
        final isLogin = currentLocation == '/login';

        // When the app is initializing, stay on splash screen
        if (authState is AuthInitial && !isSplash) {
          return '/splash';
        }

        // When loading auth status, stay on current page unless it's splash
        if (authState is AuthLoading) {
          return null;
        }

        // If authenticated, redirect away from splash/login to projects
        if (authState is Authenticated) {
          if (isSplash || isLogin) {
            return '/projects';
          }
          return null;
        }

        // If not authenticated, redirect to login (except if already there)
        if (authState is Unauthenticated) {
          if (!isLogin) {
            return '/login';
          }
          return null;
        }

        return null;
      },
    );

    // Initialize auth check after router is set up
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authBloc.add(CheckAuthStatus());
    });
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  void setThemeMode(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.userRepository),
        RepositoryProvider.value(value: widget.projectRepository),
        RepositoryProvider.value(value: widget.taskRepository),
        RepositoryProvider.value(value: widget.reportRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider(
            create:
                (context) =>
                    ProjectBloc(projectRepository: widget.projectRepository),
          ),
          BlocProvider(
            create:
                (context) => TaskBloc(taskRepository: widget.taskRepository),
          ),
          BlocProvider(
            create:
                (context) =>
                    ReportBloc(reportRepository: widget.reportRepository),
          ),
        ],
        child: MaterialApp.router(
          title: 'TaskFlow Mini',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeMode,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

// Helper class to notify GoRouter of BLoC state changes
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
