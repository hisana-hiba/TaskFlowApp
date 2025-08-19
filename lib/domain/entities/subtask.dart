import 'package:equatable/equatable.dart';

class Subtask extends Equatable {
  final String id;
  final String taskId;
  final String title;
  final String status;
  final String? assigneeId;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const Subtask({
    required this.id,
    required this.taskId,
    required this.title,
    required this.status,
    this.assigneeId,
    required this.createdAt,
    required this.updatedAt,
  });
  
  @override
  List<Object?> get props => [
    id,
    taskId,
    title,
    status,
    assigneeId,
    createdAt,
    updatedAt,
  ];
}