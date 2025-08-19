import '../../domain/entities/task.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/task_model.dart';
import '../models/subtask_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final LocalDataSource dataSource;
  
  TaskRepositoryImpl({required this.dataSource});
  
  @override
  Future<List<Task>> getTasksByProject(String projectId) async {
    return await dataSource.getTasksByProject(projectId);
  }
  
  @override
  Future<Task?> getTaskById(String id) async {
    return await dataSource.getTaskById(id);
  }
  
  @override
  Future<Task> createTask(Task task) async {
    final taskModel = TaskModel(
      id: task.id,
      projectId: task.projectId,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      startDate: task.startDate,
      dueDate: task.dueDate,
      estimateHours: task.estimateHours,
      timeSpentHours: task.timeSpentHours,
      labels: task.labels,
      assigneeIds: task.assigneeIds,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
    return await dataSource.createTask(taskModel);
  }
  
  @override
  Future<Task> updateTask(Task task) async {
    final taskModel = TaskModel(
      id: task.id,
      projectId: task.projectId,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      startDate: task.startDate,
      dueDate: task.dueDate,
      estimateHours: task.estimateHours,
      timeSpentHours: task.timeSpentHours,
      labels: task.labels,
      assigneeIds: task.assigneeIds,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
    return await dataSource.updateTask(taskModel);
  }
  
  @override
  Future<void> deleteTask(String id) async {
    await dataSource.deleteTask(id);
  }
  
  @override
  Future<Task> assignUsers(String taskId, List<String> userIds) async {
    final task = await dataSource.getTaskById(taskId);
    if (task == null) throw Exception('Task not found');
    
    final updatedTask = TaskModel(
      id: task.id,
      projectId: task.projectId,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      startDate: task.startDate,
      dueDate: task.dueDate,
      estimateHours: task.estimateHours,
      timeSpentHours: task.timeSpentHours,
      labels: task.labels,
      assigneeIds: userIds,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    
    return await dataSource.updateTask(updatedTask);
  }
  
  @override
  Future<List<Subtask>> getSubtasksByTask(String taskId) async {
    return await dataSource.getSubtasksByTask(taskId);
  }
  
  @override
  Future<Subtask> createSubtask(Subtask subtask) async {
    final subtaskModel = SubtaskModel(
      id: subtask.id,
      taskId: subtask.taskId,
      title: subtask.title,
      status: subtask.status,
      assigneeId: subtask.assigneeId,
      createdAt: subtask.createdAt,
      updatedAt: subtask.updatedAt,
    );
    return await dataSource.createSubtask(subtaskModel);
  }
  
  @override
  Future<Subtask> updateSubtask(Subtask subtask) async {
    final subtaskModel = SubtaskModel(
      id: subtask.id,
      taskId: subtask.taskId,
      title: subtask.title,
      status: subtask.status,
      assigneeId: subtask.assigneeId,
      createdAt: subtask.createdAt,
      updatedAt: subtask.updatedAt,
    );
    return await dataSource.updateSubtask(subtaskModel);
  }
  
  @override
  Future<void> deleteSubtask(String id) async {
    await dataSource.deleteSubtask(id);
  }
}