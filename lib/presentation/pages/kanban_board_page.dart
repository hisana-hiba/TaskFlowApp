import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'task_detail_page.dart';

/// Simple Kanban board page.
/// - Displays columns for statuses defined in `AppConstants.taskStatuses`.
/// - Loads tasks for a given `projectId` via `TaskRepository.getTasksByProject`.
/// - Supports drag-and-drop between columns. On drop it calls `taskRepository.updateTask`.
/// - Admins can move any task. Staff can move only tasks assigned to them (UI-enforced).
class KanbanBoardPage extends StatefulWidget {
  final String projectId;

  const KanbanBoardPage({super.key, required this.projectId});

  @override
  State<KanbanBoardPage> createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  late TaskRepository taskRepository;
  late UserRepository userRepository;

  Future<List<Task>> _loadTasks() async {
    return taskRepository.getTasksByProject(widget.projectId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    taskRepository = RepositoryProvider.of<TaskRepository>(context);
    userRepository = RepositoryProvider.of<UserRepository>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kanban Board')),
      body: FutureBuilder<User?>(
        future: userRepository.getCurrentUser(),
        builder: (context, userSnap) {
          final currentUser = userSnap.data;

          return FutureBuilder<List<Task>>(
            future: _loadTasks(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final tasks = snap.data ?? [];

              // group tasks by status
              final Map<String, List<Task>> columns = {
                for (final s in AppConstants.taskStatuses) s: [],
              };

              for (final t in tasks) {
                if (columns.containsKey(t.status)) {
                  columns[t.status]!.add(t);
                } else {
                  columns[AppConstants.taskStatuses.first]!.add(t);
                }
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:
                      AppConstants.taskStatuses.map((status) {
                        final columnTasks = columns[status] ?? [];
                        return Container(
                          width: 320,
                          margin: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.statusLabels[status] ?? status,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: DragTarget<Task>(
                                  onWillAccept: (task) {
                                    if (task == null) return false;
                                    // enforce staff permission: staff can only move tasks assigned to them
                                    if (currentUser?.role != UserRole.admin) {
                                      return task.assigneeIds.contains(
                                        currentUser?.id,
                                      );
                                    }
                                    return true;
                                  },
                                  onAccept: (task) async {
                                    if (task.status == status) return;
                                    final updated = Task(
                                      id: task.id,
                                      projectId: task.projectId,
                                      title: task.title,
                                      description: task.description,
                                      status: status,
                                      priority: task.priority,
                                      startDate: task.startDate,
                                      dueDate: task.dueDate,
                                      estimateHours: task.estimateHours,
                                      timeSpentHours: task.timeSpentHours,
                                      labels: task.labels,
                                      assigneeIds: task.assigneeIds,
                                      createdAt: task.createdAt,
                                      updatedAt: DateTime.now(),
                                    );

                                    try {
                                      await taskRepository.updateTask(updated);
                                      if (!mounted) return;
                                      setState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Moved "${task.title}" to ${AppConstants.statusLabels[status] ?? status}',
                                          ),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Move failed: $e'),
                                        ),
                                      );
                                    }
                                  },
                                  builder: (
                                    context,
                                    candidateData,
                                    rejectedData,
                                  ) {
                                    return Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      constraints: const BoxConstraints(
                                        minHeight: 400,
                                        maxHeight: 1200,
                                      ),
                                      child: ListView(
                                        shrinkWrap: true,
                                        children:
                                            columnTasks.map((task) {
                                              return LongPressDraggable<Task>(
                                                data: task,
                                                feedback: Material(
                                                  child: SizedBox(
                                                    width: 280,
                                                    child: Card(
                                                      elevation: 6,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              12.0,
                                                            ),
                                                        child: Text(
                                                          task.title,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyLarge,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                child: Card(
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 6,
                                                      ),
                                                  child: ListTile(
                                                    title: Text(task.title),
                                                    subtitle: Text(
                                                      'Priority: ${task.priority}',
                                                    ),
                                                    trailing:
                                                        currentUser?.role ==
                                                                    UserRole
                                                                        .admin ||
                                                                task.assigneeIds
                                                                    .contains(
                                                                      currentUser
                                                                          ?.id,
                                                                    )
                                                            ? const Icon(
                                                              Icons.drag_handle,
                                                            )
                                                            : null,
                                                    onTap: () {
                                                      // navigate to task detail
                                                      Navigator.of(
                                                        context,
                                                      ).push(
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                _,
                                                              ) => TaskDetailPage(
                                                                taskId: task.id,
                                                                projectId:
                                                                    task.projectId,
                                                              ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// End of file
