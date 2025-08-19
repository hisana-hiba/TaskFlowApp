import '../../domain/entities/subtask.dart';

class SubtaskModel extends Subtask {
  const SubtaskModel({
    required String id,
    required String taskId,
    required String title,
    required String status,
    String? assigneeId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
    id: id,
    taskId: taskId,
    title: title,
    status: status,
    assigneeId: assigneeId,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
  
  factory SubtaskModel.fromJson(Map<String, dynamic> json) {
    return SubtaskModel(
      id: json['id'],
      taskId: json['taskId'],
      title: json['title'],
      status: json['status'],
      assigneeId: json['assigneeId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'title': title,
      'status': status,
      'assigneeId': assigneeId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}