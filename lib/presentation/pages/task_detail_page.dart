import 'package:flutter/material.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/subtask.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/user_repository.dart';

class TaskDetailPage extends StatefulWidget {
  final String taskId;

  const TaskDetailPage({
    super.key,
    required this.taskId,
    required String projectId,
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  Widget _buildSubtaskCard(
    BuildContext context,
    Subtask subtask,
    UserRepository userRepository,
    User? currentUser,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    subtask.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (currentUser?.role == UserRole.admin) ...[
                  IconButton(
                    tooltip: 'Edit subtask',
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed:
                        () => _showEditSubtaskDialog(
                          context,
                          subtask,
                          userRepository,
                        ),
                  ),
                  IconButton(
                    tooltip: 'Delete subtask',
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed:
                        () => showDialog<void>(
                          context: context,
                          builder: (context) {
                            final taskRepository =
                                RepositoryProvider.of<TaskRepository>(context);
                            return AlertDialog(
                              title: const Text('Delete subtask'),
                              content: const Text(
                                'Are you sure you want to delete this subtask? This cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      await taskRepository.deleteSubtask(
                                        subtask.id,
                                      );
                                      if (!mounted) return;
                                      Navigator.of(context).pop();
                                      setState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Subtask deleted'),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      Navigator.of(context).pop();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Delete failed: $e'),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Delete'),
                                ),
                              ],
                            );
                          },
                        ),
                  ),
                ] else if (currentUser != null &&
                    subtask.assigneeId == currentUser.id) ...[
                  IconButton(
                    tooltip: 'Update status',
                    icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                    onPressed:
                        () => _showUpdateSubtaskStatusDialog(
                          context,
                          subtask,
                          userRepository,
                        ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            _buildDetailRow('Status', subtask.status),
            FutureBuilder<User?>(
              future:
                  subtask.assigneeId != null
                      ? userRepository.getUserById(subtask.assigneeId!)
                      : Future.value(null),
              builder: (context, userSnap) {
                final name = userSnap.data?.name ?? '-';
                return _buildDetailRow('Assignee', name);
              },
            ),
            _buildDetailRow('Created At', subtask.createdAt.toString()),
            _buildDetailRow('Updated At', subtask.updatedAt.toString()),
          ],
        ),
      ),
    );
  }

  Future<void> _showUpdateTaskStatusDialog(
    BuildContext context,
    Task task,
    TaskRepository taskRepository,
  ) async {
    String status = task.status;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Status'),
          content: DropdownButtonFormField<String>(
            value: status,
            items:
                AppConstants.taskStatuses
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(AppConstants.statusLabels[s] ?? s),
                      ),
                    )
                    .toList(),
            onChanged: (v) {
              if (v != null) status = v;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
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
                  Navigator.of(context).pop();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Status updated')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showUpdateSubtaskStatusDialog(
    BuildContext context,
    Subtask subtask,
    UserRepository userRepository,
  ) async {
    final taskRepository = RepositoryProvider.of<TaskRepository>(context);
    String status = subtask.status;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Subtask Status'),
          content: DropdownButtonFormField<String>(
            value: status,
            items:
                AppConstants.taskStatuses
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(AppConstants.statusLabels[s] ?? s),
                      ),
                    )
                    .toList(),
            onChanged: (v) {
              if (v != null) status = v;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updated = Subtask(
                  id: subtask.id,
                  taskId: subtask.taskId,
                  title: subtask.title,
                  status: status,
                  assigneeId: subtask.assigneeId,
                  createdAt: subtask.createdAt,
                  updatedAt: DateTime.now(),
                );

                try {
                  await taskRepository.updateSubtask(updated);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subtask status updated')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskRepository = RepositoryProvider.of<TaskRepository>(context);
    final userRepository = RepositoryProvider.of<UserRepository>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Task Detail')),
      body: FutureBuilder<Task?>(
        future: taskRepository.getTaskById(widget.taskId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Task not found'));
          }
          final task = snapshot.data!;

          return FutureBuilder<User?>(
            future: userRepository.getCurrentUser(),
            builder: (context, userSnap) {
              final currentUser = userSnap.data;

              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: ListView(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (currentUser?.role == UserRole.admin) ...[
                          IconButton(
                            tooltip: 'Edit task',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed:
                                () => _showEditDialog(
                                  context,
                                  task,
                                  taskRepository,
                                ),
                          ),
                          IconButton(
                            tooltip: 'Delete task',
                            icon: const Icon(Icons.delete_outline),
                            onPressed:
                                () => showDialog<void>(
                                  context: context,
                                  builder:
                                      (context) => AlertDialog(
                                        title: const Text('Delete task'),
                                        content: const Text(
                                          'Are you sure you want to delete this task? This cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () =>
                                                    Navigator.of(context).pop(),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () async {
                                              try {
                                                await taskRepository.deleteTask(
                                                  task.id,
                                                );
                                                if (!mounted) return;
                                                Navigator.of(context).pop();
                                                Navigator.of(
                                                  context,
                                                ).pop(); // pop detail page
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Task deleted',
                                                    ),
                                                  ),
                                                );
                                              } catch (e) {
                                                if (!mounted) return;
                                                Navigator.of(context).pop();
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Delete failed: $e',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                ),
                          ),
                        ] else if (currentUser != null &&
                            task.assigneeIds.contains(currentUser.id)) ...[
                          IconButton(
                            tooltip: 'Update status',
                            icon: const Icon(Icons.edit_calendar_outlined),
                            onPressed:
                                () => _showUpdateTaskStatusDialog(
                                  context,
                                  task,
                                  taskRepository,
                                ),
                          ),
                        ],
                        IconButton(
                          tooltip: 'Export to Excel',
                          icon: const Icon(Icons.file_download_outlined),
                          onPressed:
                              () => _exportTaskToExcel(
                                context,
                                task,
                                taskRepository,
                                userRepository,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    _buildDetailRow('Status', task.status),
                    _buildDetailRow('Priority', task.priority),
                    _buildDetailRow(
                      'Estimate Hours',
                      task.estimateHours.toString(),
                    ),
                    _buildDetailRow(
                      'Time Spent',
                      task.timeSpentHours.toString(),
                    ),
                    _buildDetailRow(
                      'Start Date',
                      task.startDate?.toString() ?? '-',
                    ),
                    _buildDetailRow(
                      'Due Date',
                      task.dueDate?.toString() ?? '-',
                    ),
                    _buildDetailRow(
                      'Labels',
                      task.labels.isNotEmpty ? task.labels.join(', ') : '-',
                    ),
                    FutureBuilder<List<User?>>(
                      future: Future.wait(
                        task.assigneeIds.map(
                          (id) => userRepository.getUserById(id),
                        ),
                      ),
                      builder: (context, userSnap) {
                        if (userSnap.connectionState ==
                            ConnectionState.waiting) {
                          return _buildDetailRow('Assignees', 'Loading...');
                        }
                        final users =
                            userSnap.data
                                ?.where((u) => u != null)
                                .cast<User>()
                                .toList() ??
                            [];
                        final names =
                            users.isNotEmpty
                                ? users.map((u) => u.name).join(', ')
                                : '-';
                        return _buildDetailRow('Assignees', names);
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildDetailRow('Created At', task.createdAt.toString()),
                    _buildDetailRow('Updated At', task.updatedAt.toString()),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Subtasks',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (currentUser?.role == UserRole.admin)
                          IconButton(
                            tooltip: 'Add subtask',
                            icon: const Icon(Icons.add_outlined),
                            onPressed:
                                () => _showCreateSubtaskDialog(
                                  context,
                                  task.id,
                                  userRepository,
                                ),
                          ),
                      ],
                    ),
                    FutureBuilder<List<Subtask>>(
                      future: taskRepository.getSubtasksByTask(task.id),
                      builder: (context, subtaskSnap) {
                        if (subtaskSnap.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final subtasks = subtaskSnap.data ?? [];
                        if (subtasks.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Text('No subtasks'),
                          );
                        }
                        return Column(
                          children:
                              subtasks
                                  .map(
                                    (subtask) => _buildSubtaskCard(
                                      context,
                                      subtask,
                                      userRepository,
                                      currentUser,
                                    ),
                                  )
                                  .toList(),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _exportTaskToExcel(
    BuildContext context,
    Task task,
    TaskRepository taskRepository,
    UserRepository userRepository,
  ) async {
    try {
      final subtasks = await taskRepository.getSubtasksByTask(task.id);

      final excel = Excel.createExcel();

      // Task sheet
      final sheet = excel['Task'];
      sheet.appendRow(['Field', 'Value']);
      sheet.appendRow(['Title', task.title]);
      sheet.appendRow(['Description', task.description]);
      sheet.appendRow(['Status', task.status]);
      sheet.appendRow(['Priority', task.priority]);
      sheet.appendRow(['Estimate Hours', task.estimateHours.toString()]);
      sheet.appendRow(['Time Spent Hours', task.timeSpentHours.toString()]);
      sheet.appendRow(['Start Date', task.startDate?.toIso8601String() ?? '-']);
      sheet.appendRow(['Due Date', task.dueDate?.toIso8601String() ?? '-']);
      sheet.appendRow([
        'Labels',
        task.labels.isNotEmpty ? task.labels.join(', ') : '-',
      ]);

      // Assignees
      if (task.assigneeIds.isNotEmpty) {
        final names = <String>[];
        for (final id in task.assigneeIds) {
          final u = await userRepository.getUserById(id);
          if (u != null) names.add(u.name);
        }
        sheet.appendRow([
          'Assignees',
          names.isNotEmpty ? names.join(', ') : '-',
        ]);
      } else {
        sheet.appendRow(['Assignees', '-']);
      }

      sheet.appendRow(['Created At', task.createdAt.toIso8601String()]);
      sheet.appendRow(['Updated At', task.updatedAt.toIso8601String()]);

      // Subtasks sheet
      final subSheet = excel['Subtasks'];
      subSheet.appendRow([
        'Title',
        'Status',
        'Assignee',
        'Created At',
        'Updated At',
      ]);
      for (final s in subtasks) {
        String assigneeName = '-';
        if (s.assigneeId != null) {
          final u = await userRepository.getUserById(s.assigneeId!);
          if (u != null) assigneeName = u.name;
        }
        subSheet.appendRow([
          s.title,
          s.status,
          assigneeName,
          s.createdAt.toIso8601String(),
          s.updatedAt.toIso8601String(),
        ]);
      }

      final bytes = excel.encode();
      if (bytes == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to generate Excel file')),
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/task_${task.id}_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      );
      await file.writeAsBytes(bytes, flush: true);

      // Share the file (use XFile and shareXFiles)
      final xfile = XFile(file.path);
      await Share.shareXFiles([xfile], text: 'Exported task: ${task.title}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    Task task,
    TaskRepository taskRepository,
  ) async {
    final _titleController = TextEditingController(text: task.title);
    final _descriptionController = TextEditingController(
      text: task.description,
    );
    String _status = task.status;
    String _priority = task.priority;
    final _estimateController = TextEditingController(
      text: task.estimateHours.toString(),
    );
    final _timeSpentController = TextEditingController(
      text: task.timeSpentHours.toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      AppConstants.taskStatuses.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(AppConstants.statusLabels[s] ?? s),
                        );
                      }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      _status = v;
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      AppConstants.priorities.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(AppConstants.priorityLabels[p] ?? p),
                        );
                      }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      _priority = v;
                    }
                  },
                ),
                TextField(
                  controller: _estimateController,
                  decoration: const InputDecoration(
                    labelText: 'Estimate Hours',
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _timeSpentController,
                  decoration: const InputDecoration(
                    labelText: 'Time Spent Hours',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Build updated task
                final updated = Task(
                  id: task.id,
                  projectId: task.projectId,
                  title: _titleController.text.trim(),
                  description: _descriptionController.text.trim(),
                  status: _status,
                  priority: _priority,
                  startDate: task.startDate,
                  dueDate: task.dueDate,
                  estimateHours:
                      double.tryParse(_estimateController.text) ??
                      task.estimateHours,
                  timeSpentHours:
                      double.tryParse(_timeSpentController.text) ??
                      task.timeSpentHours,
                  labels: task.labels,
                  assigneeIds: task.assigneeIds,
                  createdAt: task.createdAt,
                  updatedAt: DateTime.now(),
                );

                try {
                  await taskRepository.updateTask(updated);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  setState(() {}); // trigger rebuild to refetch task
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Task updated')));
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditSubtaskDialog(
    BuildContext context,
    Subtask subtask,
    UserRepository userRepository,
  ) async {
    final taskRepository = RepositoryProvider.of<TaskRepository>(context);

    // load users for assignee dropdown
    final users = await userRepository.getAllUsers();

    String status = subtask.status;
    String? assigneeId = subtask.assigneeId;
    final titleController = TextEditingController(text: subtask.title);

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Subtask'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      AppConstants.taskStatuses.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(AppConstants.statusLabels[s] ?? s),
                        );
                      }).toList(),
                  onChanged: (v) {
                    if (v != null) status = v;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  value: assigneeId,
                  decoration: const InputDecoration(
                    labelText: 'Assignee',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    ...users.map(
                      (u) => DropdownMenuItem(value: u.id, child: Text(u.name)),
                    ),
                  ],
                  onChanged: (v) {
                    assigneeId = v;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updated = Subtask(
                  id: subtask.id,
                  taskId: subtask.taskId,
                  title: titleController.text.trim(),
                  status: status,
                  assigneeId: assigneeId,
                  createdAt: subtask.createdAt,
                  updatedAt: DateTime.now(),
                );

                try {
                  await taskRepository.updateSubtask(updated);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subtask updated')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCreateSubtaskDialog(
    BuildContext context,
    String taskId,
    UserRepository userRepository,
  ) async {
    final taskRepository = RepositoryProvider.of<TaskRepository>(context);

    final users = await userRepository.getAllUsers();

    String status = AppConstants.taskStatuses.first;
    String? assigneeId;
    final titleController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Subtask'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      AppConstants.taskStatuses
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(AppConstants.statusLabels[s] ?? s),
                            ),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) status = v;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  value: assigneeId,
                  decoration: const InputDecoration(
                    labelText: 'Assignee',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Unassigned'),
                    ),
                    ...users.map(
                      (u) => DropdownMenuItem(value: u.id, child: Text(u.name)),
                    ),
                  ],
                  onChanged: (v) {
                    assigneeId = v;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newSub = Subtask(
                  id: '',
                  taskId: taskId,
                  title: titleController.text.trim(),
                  status: status,
                  assigneeId: assigneeId,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                try {
                  await taskRepository.createSubtask(newSub);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subtask created')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Create failed: $e')));
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
}
