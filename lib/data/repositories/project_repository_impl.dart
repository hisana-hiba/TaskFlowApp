import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final LocalDataSource dataSource;
  
  ProjectRepositoryImpl({required this.dataSource});
  
  @override
  Future<List<Project>> getAllProjects() async {
    return await dataSource.getAllProjects();
  }
  
  @override
  Future<Project?> getProjectById(String id) async {
    return await dataSource.getProjectById(id);
  }
  
  @override
  Future<Project> createProject(Project project) async {
    final projectModel = ProjectModel(
      id: project.id,
      name: project.name,
      description: project.description,
      archived: project.archived,
      createdAt: project.createdAt,
      updatedAt: project.updatedAt,
    );
    return await dataSource.createProject(projectModel);
  }
  
  @override
  Future<Project> updateProject(Project project) async {
    final projectModel = ProjectModel(
      id: project.id,
      name: project.name,
      description: project.description,
      archived: project.archived,
      createdAt: project.createdAt,
      updatedAt: project.updatedAt,
    );
    return await dataSource.updateProject(projectModel);
  }
  
  @override
  Future<void> archiveProject(String id) async {
    await dataSource.archiveProject(id);
  }
}