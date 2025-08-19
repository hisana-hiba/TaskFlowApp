import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmanagementapp/domain/entities/subtask.dart';
import 'package:taskmanagementapp/presentation/pages/task_detail_page.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/task/task_bloc.dart';
import '../widgets/task_card.dart';
import '../widgets/create_task_bottom_sheet.dart';
import '../widgets/task_filters.dart';

class TaskListPage extends StatefulWidget {
  final String projectId;

  const TaskListPage({Key? key, required this.projectId}) : super(key: key);

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _statusFilter;
  String? _priorityFilter;
  String? _assigneeFilter;
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks(widget.projectId));
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final userRepository = context.read<UserRepository>();
    final users = await userRepository.getAllUsers();
    setState(() {
      _users = users;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TaskFilters(
            searchController: _searchController,
            statusFilter: _statusFilter,
            priorityFilter: _priorityFilter,
            assigneeFilter: _assigneeFilter,
            users: _users,
            onSearchChanged: (value) {
              setState(() {
                // Trigger rebuild to apply search
              });
            },
            onStatusChanged: (value) {
              setState(() {
                _statusFilter = value;
              });
            },
            onPriorityChanged: (value) {
              setState(() {
                _priorityFilter = value;
              });
            },
            onAssigneeChanged: (value) {
              setState(() {
                _assigneeFilter = value;
              });
            },
          ),
          Expanded(
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                if (state is TaskLoading) {
                  return _buildLoadingState();
                } else if (state is TasksLoaded) {
                  final filteredTasks = _getFilteredTasks(state.tasks);

                  if (filteredTasks.isEmpty) {
                    return EmptyState(
                      message:
                          state.tasks.isEmpty
                              ? 'No tasks yet'
                              : 'No tasks match your filters',
                      icon: Icons.task_outlined,
                      actionLabel: state.tasks.isEmpty ? 'Create Task' : null,
                      onAction:
                          state.tasks.isEmpty
                              ? () => _showCreateTaskDialog(context)
                              : null,
                    );
                  }

                  return _buildTasksList(filteredTasks, state.subtasksByTask);
                } else if (state is TaskError) {
                  return ErrorState(
                    message: state.message,
                    onRetry: () {
                      context.read<TaskBloc>().add(LoadTasks(widget.projectId));
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is Authenticated &&
              authState.user.role == UserRole.admin) {
            return FloatingActionButton(
              backgroundColor: const Color.fromARGB(255, 3, 110, 125),
              foregroundColor: Colors.white, 
              onPressed: () => _showCreateTaskDialog(context),
              child: const Icon(Icons.add),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  List<Task> _getFilteredTasks(List<Task> tasks) {
    var filtered = tasks;

    if (_statusFilter != null) {
      filtered =
          filtered.where((task) => task.status == _statusFilter).toList();
    }

    if (_priorityFilter != null) {
      filtered =
          filtered.where((task) => task.priority == _priorityFilter).toList();
    }

    if (_assigneeFilter != null) {
      filtered =
          filtered
              .where((task) => task.assigneeIds.contains(_assigneeFilter))
              .toList();
    }

    final searchQuery = _searchController.text.toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered =
          filtered
              .where(
                (task) =>
                    task.title.toLowerCase().contains(searchQuery) ||
                    task.description.toLowerCase().contains(searchQuery) ||
                    task.labels.any(
                      (label) => label.toLowerCase().contains(searchQuery),
                    ),
              )
              .toList();
    }

    return filtered;
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: LoadingSkeleton(height: 150),
        );
      },
    );
  }

  Widget _buildTasksList(
    List<Task> tasks,
    Map<String, List<dynamic>> subtasksByTask,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final subtasks = subtasksByTask[task.id] ?? [];

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TaskCard(
            task: task,
            subtasks: subtasks.cast<Subtask>(),
            users: _users,
            onTap: () {
              // Navigate to task detail page
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) =>
                          TaskDetailPage(taskId: task.id, projectId: ''),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showCreateTaskDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (ctx) => CreateTaskBottomSheet(
            projectId: widget.projectId,
            users: _users,
            onCreate: (task, subtasks) {
              context.read<TaskBloc>().add(
                CreateTaskWithSubtasks(task: task, subtasks: subtasks),
              );
            },
          ),
    );
  }
}
