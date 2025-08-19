import '../entities/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getAllProjects();
  Future<Project?> getProjectById(String id);
  Future<Project> createProject(Project project);
  Future<Project> updateProject(Project project);
  Future<void> archiveProject(String id);
}