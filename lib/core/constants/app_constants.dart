class AppConstants {
  static const String appName = 'TaskFlow Mini';
  
  // Status values
  static const List<String> taskStatuses = [
    'todo',
    'inProgress',
    'blocked',
    'inReview',
    'done',
  ];
  
  static const List<String> priorities = [
    'low',
    'medium',
    'high',
    'critical',
  ];
  
  static const Map<String, String> statusLabels = {
    'todo': 'To Do',
    'inProgress': 'In Progress',
    'blocked': 'Blocked',
    'inReview': 'In Review',
    'done': 'Done',
  };
  
  static const Map<String, String> priorityLabels = {
    'low': 'Low',
    'medium': 'Medium',
    'high': 'High',
    'critical': 'Critical',
  };
}