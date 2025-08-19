import '../../domain/entities/project_report.dart';

import '../../domain/repositories/report_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../core/utils/date_utils.dart';

class ReportRepositoryImpl implements ReportRepository {
  final TaskRepository taskRepository;
  final UserRepository userRepository;
  
  ReportRepositoryImpl({
    required this.taskRepository,
    required this.userRepository,
  });
  
  @override
  Future<ProjectReport> getProjectReport(String projectId) async {
    final tasks = await taskRepository.getTasksByProject(projectId);
    final users = await userRepository.getAllUsers();
    
    int totalTasks = tasks.length;
    int doneTasks = 0;
    int inProgressTasks = 0;
    int blockedTasks = 0;
    int overdueTasks = 0;
    
    Map<String, List<TaskSummary>> openTasksByAssignee = {};
    
    for (final task in tasks) {
      // Count by status
      switch (task.status) {
        case 'done':
          doneTasks++;
          break;
        case 'inProgress':
          inProgressTasks++;
          break;
        case 'blocked':
          blockedTasks++;
          break;
      }
      
      // Check if overdue
      if (task.status != 'done' && AppDateUtils.isOverdue(task.dueDate)) {
        overdueTasks++;
      }
      
      // Group open tasks by assignee
      if (task.status != 'done') {
        for (final assigneeId in task.assigneeIds) {
          final user = users.firstWhere((u) => u.id == assigneeId);
          final taskSummary = TaskSummary(
            id: task.id,
            title: task.title,
            status: task.status,
            priority: task.priority,
            dueDate: task.dueDate,
          );
          
          if (openTasksByAssignee.containsKey(user.name)) {
            openTasksByAssignee[user.name]!.add(taskSummary);
          } else {
            openTasksByAssignee[user.name] = [taskSummary];
          }
        }
      }
    }
    
    double completionPercentage = totalTasks > 0 ? (doneTasks / totalTasks) * 100 : 0;
    
    return ProjectReport(
      projectId: projectId,
      totalTasks: totalTasks,
      doneTasks: doneTasks,
      inProgressTasks: inProgressTasks,
      blockedTasks: blockedTasks,
      overdueTasks: overdueTasks,
      completionPercentage: completionPercentage,
      openTasksByAssignee: openTasksByAssignee,
    );
  }
}