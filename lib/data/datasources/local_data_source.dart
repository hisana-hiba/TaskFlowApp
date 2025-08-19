import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/project_model.dart';
import '../models/task_model.dart';
import '../models/subtask_model.dart';

class LocalDataSource {
  final _uuid = const Uuid();

  // In-memory storage
  final Map<String, UserModel> _users = {};
  final Map<String, ProjectModel> _projects = {};
  final Map<String, TaskModel> _tasks = {};
  final Map<String, SubtaskModel> _subtasks = {};
  String? _currentUserId;

  Future<void> initialize() async {
    // Load seed data
    final String jsonString = await rootBundle.loadString(
      'assets/data/seed_data.json',
    );
    final Map<String, dynamic> data = json.decode(jsonString);

    // Load users
    for (final userData in data['users']) {
      final user = UserModel.fromJson(userData);
      _users[user.id] = user;
    }

    // Load projects
    for (final projectData in data['projects']) {
      final project = ProjectModel.fromJson(projectData);
      _projects[project.id] = project;
    }

    // Load tasks
    for (final taskData in data['tasks']) {
      final task = TaskModel.fromJson(taskData);
      _tasks[task.id] = task;
    }

    // Load subtasks
    for (final subtaskData in data['subtasks']) {
      final subtask = SubtaskModel.fromJson(subtaskData);
      _subtasks[subtask.id] = subtask;
    }

    // Do not set a default current user on initialize so the app
    // starts in an unauthenticated state. Current user remains null.
  }

  // Simulate network delay
  Future<T> _simulateDelay<T>(T data) async {
    await Future.delayed(
      Duration(milliseconds: 500 + (DateTime.now().millisecond % 300)),
    );
    return data;
  }

  // User operations
  Future<List<UserModel>> getAllUsers() async {
    return _simulateDelay(_users.values.toList());
  }

  Future<UserModel?> getUserById(String id) async {
    return _simulateDelay(_users[id]);
  }

  Future<UserModel?> getCurrentUser() async {
    if (_currentUserId == null) return null;
    return _simulateDelay(_users[_currentUserId]);
  }

  Future<void> setCurrentUser(String userId) async {
    await _simulateDelay(null);
    _currentUserId = userId;
  }

  // Project operations
  Future<List<ProjectModel>> getAllProjects() async {
    return _simulateDelay(_projects.values.where((p) => !p.archived).toList());
  }

  Future<ProjectModel?> getProjectById(String id) async {
    return _simulateDelay(_projects[id]);
  }

  Future<ProjectModel> createProject(ProjectModel project) async {
    final newProject = ProjectModel(
      id: _uuid.v4(),
      name: project.name,
      description: project.description,
      archived: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _projects[newProject.id] = newProject;
    return _simulateDelay(newProject);
  }

  Future<ProjectModel> updateProject(ProjectModel project) async {
    final updated = ProjectModel(
      id: project.id,
      name: project.name,
      description: project.description,
      archived: project.archived,
      createdAt: project.createdAt,
      updatedAt: DateTime.now(),
    );
    _projects[updated.id] = updated;
    return _simulateDelay(updated);
  }

  Future<void> archiveProject(String id) async {
    await _simulateDelay(null);
    final project = _projects[id];
    if (project != null) {
      _projects[id] = ProjectModel(
        id: project.id,
        name: project.name,
        description: project.description,
        archived: true,
        createdAt: project.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

  // Task operations
  Future<List<TaskModel>> getTasksByProject(String projectId) async {
    return _simulateDelay(
      _tasks.values.where((task) => task.projectId == projectId).toList(),
    );
  }

  Future<TaskModel?> getTaskById(String id) async {
    return _simulateDelay(_tasks[id]);
  }

  Future<TaskModel> createTask(TaskModel task) async {
    final newTask = TaskModel(
      id: _uuid.v4(),
      projectId: task.projectId,
      title: task.title,
      description: task.description,
      status: task.status,
      priority: task.priority,
      startDate: task.startDate,
      dueDate: task.dueDate,
      estimateHours: task.estimateHours,
      timeSpentHours: 0,
      labels: task.labels,
      assigneeIds: task.assigneeIds,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _tasks[newTask.id] = newTask;
    return _simulateDelay(newTask);
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    final updated = TaskModel(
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
      updatedAt: DateTime.now(),
    );
    _tasks[updated.id] = updated;
    return _simulateDelay(updated);
  }

  Future<void> deleteTask(String id) async {
    await _simulateDelay(null);
    _tasks.remove(id);
    // Also delete subtasks
    _subtasks.removeWhere((_, subtask) => subtask.taskId == id);
  }

  // Subtask operations
  Future<List<SubtaskModel>> getSubtasksByTask(String taskId) async {
    return _simulateDelay(
      _subtasks.values.where((subtask) => subtask.taskId == taskId).toList(),
    );
  }

  Future<SubtaskModel> createSubtask(SubtaskModel subtask) async {
    final newSubtask = SubtaskModel(
      id: _uuid.v4(),
      taskId: subtask.taskId,
      title: subtask.title,
      status: subtask.status,
      assigneeId: subtask.assigneeId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _subtasks[newSubtask.id] = newSubtask;
    return _simulateDelay(newSubtask);
  }

  Future<SubtaskModel> updateSubtask(SubtaskModel subtask) async {
    final updated = SubtaskModel(
      id: subtask.id,
      taskId: subtask.taskId,
      title: subtask.title,
      status: subtask.status,
      assigneeId: subtask.assigneeId,
      createdAt: subtask.createdAt,
      updatedAt: DateTime.now(),
    );
    _subtasks[updated.id] = updated;
    return _simulateDelay(updated);
  }

  Future<void> deleteSubtask(String id) async {
    await _simulateDelay(null);
    _subtasks.remove(id);
  }
}
