import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/project_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/project/project_bloc.dart';
import 'task_list_page.dart';
import 'report_page.dart';
import 'kanban_board_page.dart';

class ProjectDetailPage extends StatefulWidget {
  final String projectId;

  const ProjectDetailPage({Key? key, required this.projectId})
    : super(key: key);

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  Project? _project;

  @override
  void initState() {
    super.initState();
    _loadProject();
  }

  Future<void> _loadProject() async {
    final projectRepository = context.read<ProjectRepository>();
    final project = await projectRepository.getProjectById(widget.projectId);
    if (mounted) {
      setState(() {
        _project = project;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_project == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_project!.name),
          bottom: const TabBar(tabs: [Tab(text: 'Tasks',), Tab(text: 'Report')]),
          actions: [
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is Authenticated &&
                    state.user.role == UserRole.admin) {
                  return PopupMenuButton<String>(
                    itemBuilder:
                        (context) => [
                          const PopupMenuItem(
                            value: 'archive',
                            child: Text('Archive Project'),
                          ),
                        ],
                    onSelected: (value) {
                      if (value == 'archive') {
                        context.read<ProjectBloc>().add(
                          ArchiveProject(widget.projectId),
                        );
                        context.go('/projects');
                      }
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            IconButton(
              tooltip: 'Open Kanban',
              icon: const Icon(Icons.view_kanban_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (_) => KanbanBoardPage(projectId: widget.projectId),
                  ),
                );
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            TaskListPage(projectId: widget.projectId),
            ReportPage(projectId: widget.projectId),
          ],
        ),
      ),
    );
  }
}
