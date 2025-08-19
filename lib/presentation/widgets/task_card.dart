import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/user.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final List<Subtask> subtasks;
  final List<User> users;
  final VoidCallback onTap;

  const TaskCard({
    Key? key,
    required this.task,
    required this.subtasks,
    required this.users,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final assignees = users.where((user) => task.assigneeIds.contains(user.id)).toList();
    final completedSubtasks = subtasks.where((s) => s.status == 'done').length;
    final totalSubtasks = subtasks.length;
    final double  progress = totalSubtasks > 0 ? completedSubtasks / totalSubtasks : 0;
    final isOverdue = task.status != 'done' && AppDateUtils.isOverdue(task.dueDate);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _buildStatusChip(context, task.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              if (totalSubtasks > 0) ...[
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                  color: Theme.of(context).colorScheme.primary,
                  minHeight: 4,
                ),
                const SizedBox(height: 4),
                Text(
                  '$completedSubtasks/$totalSubtasks subtasks completed',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  _buildPriorityChip(context, task.priority),
                  const SizedBox(width: 8),
                  if (task.dueDate != null) ...[
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: isOverdue ? Colors.red : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppDateUtils.formatDate(task.dueDate!),
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverdue ? Colors.red : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  const Spacer(),
                  ...assignees.map((user) => Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        user.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  )),
                ],
              ),
              if (task.labels.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: task.labels.map((label) => Chip(
                    label: Text(label, style: const TextStyle(fontSize: 10)),
                    padding: const EdgeInsets.all(0),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    final color = _getStatusColor(status);
    return Chip(
      label: Text(
        AppConstants.statusLabels[status] ?? status,
        style: TextStyle(color: color, fontSize: 12),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildPriorityChip(BuildContext context, String priority) {
    final color = _getPriorityColor(priority);
    return Chip(
      label: Text(
        AppConstants.priorityLabels[priority] ?? priority,
        style: TextStyle(color: color, fontSize: 12),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'done':
        return Colors.green;
      case 'inProgress':
        return Colors.blue;
      case 'blocked':
        return Colors.red;
      case 'inReview':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow[700]!;
      default:
        return Colors.grey;
    }
  }
}