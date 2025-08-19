import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final String status;
  final String priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final double estimateHours;
  final double timeSpentHours;
  final List<String> labels;
  final List<String> assigneeIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
    required this.estimateHours,
    required this.timeSpentHours,
    required this.labels,
    required this.assigneeIds,
    required this.createdAt,
    required this.updatedAt,
  });
  
  @override
  List<Object?> get props => [
    id,
    projectId,
    title,
    description,
    status,
    priority,
    startDate,
    dueDate,
    estimateHours,
    timeSpentHours,
    labels,
    assigneeIds,
    createdAt,
    updatedAt,
  ];
}