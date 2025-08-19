import '../entities/project_report.dart';

abstract class ReportRepository {
  Future<ProjectReport> getProjectReport(String projectId);
}