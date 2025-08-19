import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required String id,
    required String projectId,
    required String title,
    required String description,
    required String status,
    required String priority,
    DateTime? startDate,
    DateTime? dueDate,
    required double estimateHours,
    required double timeSpentHours,
    required List<String> labels,
    required List<String> assigneeIds,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
    id: id,
    projectId: projectId,
    title: title,
    description: description,
    status: status,
    priority: priority,
    startDate: startDate,
    dueDate: dueDate,
    estimateHours: estimateHours,
    timeSpentHours: timeSpentHours,
    labels: labels,
    assigneeIds: assigneeIds,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
  
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      projectId: json['projectId'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      priority: json['priority'],
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      estimateHours: (json['estimateHours'] ?? 0).toDouble(),
      timeSpentHours: (json['timeSpentHours'] ?? 0).toDouble(),
      labels: List<String>.from(json['labels'] ?? []),
      assigneeIds: List<String>.from(json['assigneeIds'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'startDate': startDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'estimateHours': estimateHours,
      'timeSpentHours': timeSpentHours,
      'labels': labels,
      'assigneeIds': assigneeIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}