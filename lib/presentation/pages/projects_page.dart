import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taskmanagementapp/main.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/user.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/project/project_bloc.dart';
import '../widgets/project_card.dart';
import '../widgets/create_project_dialog.dart';
import 'kanban_board_page.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  @override
  void initState() {
    super.initState();
    // Add post frame callback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProjectBloc>().add(LoadProjects());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () {
                final themeMode =
                    Theme.of(context).brightness == Brightness.dark
                        ? ThemeMode.light
                        : ThemeMode.dark;
                (context.findAncestorStateOfType<MyAppState>())?.setThemeMode(
                  themeMode,
                );
              },
            ),
          ],
        ),
        actions: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is Authenticated) {
                return PopupMenuButton<String>(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person),
                        const SizedBox(width: 8),
                        Text(state.user.name),
                      ],
                    ),
                  ),
                  itemBuilder:
                      (context) => [
                        const PopupMenuItem(
                          value: 'logout',
                          child: Text('Logout'),
                        ),
                      ],
                  onSelected: (value) {
                    if (value == 'logout' && mounted) {
                      context.read<AuthBloc>().add(LogoutUser());
                      context.go('/login');
                    }
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<ProjectBloc, ProjectState>(
        builder: (context, state) {
          if (state is ProjectLoading) {
            return _buildLoadingState();
          } else if (state is ProjectsLoaded) {
            if (state.projects.isEmpty) {
              return EmptyState(
                message: 'No projects yet',
                icon: Icons.folder_outlined,
                actionLabel: 'Create Project',
                onAction: () {
                  if (mounted) {
                    _showCreateProjectDialog(context);
                  }
                },
              );
            }
            return _buildProjectsList(state.projects);
          } else if (state is ProjectError) {
            return ErrorState(
              message: state.message,
              onRetry: () {
                if (mounted) {
                  context.read<ProjectBloc>().add(LoadProjects());
                }
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
     floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
  builder: (context, authState) {
    if (authState is Authenticated &&
        authState.user.role == UserRole.admin) {
      return FloatingActionButton(
       backgroundColor: const Color.fromARGB(255, 3, 110, 125),
        foregroundColor: Colors.white, 
        onPressed: () {
          if (mounted) {
            _showCreateProjectDialog(context);
          }
        },
        child: const Icon(Icons.add),
      );
    }
    return const SizedBox.shrink();
  },
),

    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: LoadingSkeleton(height: 120),
        );
      },
    );
  }

  Widget _buildProjectsList(List<Project> projects) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ProjectCard(
            project: project,
            onTap: () {
              if (mounted) {
                context.go('/projects/${project.id}');
              }
            },
            onOpenKanban: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => KanbanBoardPage(projectId: project.id),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showCreateProjectDialog(BuildContext context) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder:
          (dialogContext) => CreateProjectDialog(
            onCreateProject: (name, description) {
              if (mounted) {
                context.read<ProjectBloc>().add(
                  CreateProject(name: name, description: description),
                );
              }
            },
          ),
    );
  }
}
