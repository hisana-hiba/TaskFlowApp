import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmanagementapp/core/constants/app_constants.dart';
import '../../core/widgets/loading_skeleton.dart';
import '../../core/widgets/error_state.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/project_report.dart';
import '../blocs/report/report_bloc.dart';

class ReportPage extends StatefulWidget {
  final String projectId;

  const ReportPage({super.key, required this.projectId});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReportBloc>().add(LoadProjectReport(widget.projectId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        if (state is ReportLoading) {
          return _buildLoadingState();
        } else if (state is ReportLoaded) {
          return _buildReport(state.report);
        } else if (state is ReportError) {
          return ErrorState(
            message: state.message,
            onRetry: () {
              context.read<ReportBloc>().add(
                LoadProjectReport(widget.projectId),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LoadingSkeleton(height: 200),
          const SizedBox(height: 24),
          const LoadingSkeleton(height: 40),
          const SizedBox(height: 16),
          ...List.generate(
            3,
            (index) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: LoadingSkeleton(height: 60),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReport(ProjectReport report) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsTiles(report),
          const SizedBox(height: 24),
          _buildOpenTasksTable(report),
        ],
      ),
    );
  }

  Widget _buildStatsTiles(ProjectReport report) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        ReportTile(
          title: 'Total Tasks',
          value: report.totalTasks.toString(),
          icon: Icons.task_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        ReportTile(
          title: 'Done',
          value: report.doneTasks.toString(),
          icon: Icons.check_circle_outline,
          color: Colors.green,
        ),
        ReportTile(
          title: 'In Progress',
          value: report.inProgressTasks.toString(),
          icon: Icons.pending_outlined,
          color: Colors.orange,
        ),
        ReportTile(
          title: 'Blocked',
          value: report.blockedTasks.toString(),
          icon: Icons.block_outlined,
          color: Colors.red,
        ),
        ReportTile(
          title: 'Overdue',
          value: report.overdueTasks.toString(),
          icon: Icons.schedule_outlined,
          color: Colors.deepOrange,
        ),
        ReportTile(
          title: 'Completion',
          value: '${report.completionPercentage.toStringAsFixed(1)}%',
          icon: Icons.pie_chart_outline,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ],
    );
  }

  Widget _buildOpenTasksTable(ProjectReport report) {
    if (report.openTasksByAssignee.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Open Tasks by Assignee',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Assignee')),
                DataColumn(label: Text('Task')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Priority')),
                DataColumn(label: Text('Due Date')),
              ],
              rows: _buildDataRows(report),
            ),
          ),
        ),
      ],
    );
  }

  List<DataRow> _buildDataRows(ProjectReport report) {
    final rows = <DataRow>[];

    report.openTasksByAssignee.forEach((assignee, tasks) {
      for (int i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        rows.add(
          DataRow(
            cells: [
              DataCell(Text(i == 0 ? assignee : '')),
              DataCell(Text(task.title)),
              DataCell(_buildStatusChip(task.status)),
              DataCell(_buildPriorityChip(task.priority)),
              DataCell(
                Text(
                  task.dueDate != null
                      ? AppDateUtils.formatDate(task.dueDate!)
                      : '-',
                ),
              ),
            ],
          ),
        );
      }
    });

    return rows;
  }

  Widget _buildStatusChip(String status) {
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

  Widget _buildPriorityChip(String priority) {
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

class ReportTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const ReportTile({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
