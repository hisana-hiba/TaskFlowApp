import 'package:equatable/equatable.dart';

class Project extends Equatable {
  final String id;
  final String name;
  final String description;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
  
  @override
  List<Object?> get props => [id, name, description, archived, createdAt, updatedAt];
}