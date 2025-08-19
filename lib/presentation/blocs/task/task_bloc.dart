import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/entities/subtask.dart';
import '../../../domain/repositories/task_repository.dart';

// Events
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasks extends TaskEvent {
  final String projectId;

  const LoadTasks(this.projectId);

  @override
  List<Object?> get props => [projectId];
}

class CreateTask extends TaskEvent {
  final Task task;

  const CreateTask(this.task);

  @override
  List<Object?> get props => [task];
}

class CreateTaskWithSubtasks extends TaskEvent {
  final Task task;
  final List<Subtask> subtasks;

  const CreateTaskWithSubtasks({required this.task, required this.subtasks});

  @override
  List<Object?> get props => [task, subtasks];
}

class UpdateTask extends TaskEvent {
  final Task task;

  const UpdateTask(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTask extends TaskEvent {
  final String taskId;

  const DeleteTask(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class AssignUsers extends TaskEvent {
  final String taskId;
  final List<String> userIds;

  const AssignUsers({required this.taskId, required this.userIds});

  @override
  List<Object?> get props => [taskId, userIds];
}

class LoadSubtasks extends TaskEvent {
  final String taskId;

  const LoadSubtasks(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class CreateSubtask extends TaskEvent {
  final Subtask subtask;

  const CreateSubtask(this.subtask);

  @override
  List<Object?> get props => [subtask];
}

class UpdateSubtask extends TaskEvent {
  final Subtask subtask;

  const UpdateSubtask(this.subtask);

  @override
  List<Object?> get props => [subtask];
}

class DeleteSubtask extends TaskEvent {
  final String subtaskId;

  const DeleteSubtask(this.subtaskId);

  @override
  List<Object?> get props => [subtaskId];
}

// States
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TasksLoaded extends TaskState {
  final List<Task> tasks;
  final Map<String, List<Subtask>> subtasksByTask;
  final String? statusFilter;
  final String? priorityFilter;
  final String? assigneeFilter;
  final String searchQuery;

  const TasksLoaded({
    required this.tasks,
    this.subtasksByTask = const {},
    this.statusFilter,
    this.priorityFilter,
    this.assigneeFilter,
    this.searchQuery = '',
  });

  List<Task> get filteredTasks {
    var filtered = tasks;

    if (statusFilter != null) {
      filtered = filtered.where((task) => task.status == statusFilter).toList();
    }

    if (priorityFilter != null) {
      filtered =
          filtered.where((task) => task.priority == priorityFilter).toList();
    }

    if (assigneeFilter != null) {
      filtered =
          filtered
              .where((task) => task.assigneeIds.contains(assigneeFilter))
              .toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered =
          filtered
              .where(
                (task) =>
                    task.title.toLowerCase().contains(query) ||
                    task.description.toLowerCase().contains(query) ||
                    task.labels.any(
                      (label) => label.toLowerCase().contains(query),
                    ),
              )
              .toList();
    }

    return filtered;
  }

  TasksLoaded copyWith({
    List<Task>? tasks,
    Map<String, List<Subtask>>? subtasksByTask,
    String? statusFilter,
    String? priorityFilter,
    String? assigneeFilter,
    String? searchQuery,
  }) {
    return TasksLoaded(
      tasks: tasks ?? this.tasks,
      subtasksByTask: subtasksByTask ?? this.subtasksByTask,
      statusFilter: statusFilter ?? this.statusFilter,
      priorityFilter: priorityFilter ?? this.priorityFilter,
      assigneeFilter: assigneeFilter ?? this.assigneeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    tasks,
    subtasksByTask,
    statusFilter,
    priorityFilter,
    assigneeFilter,
    searchQuery,
  ];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;
  String? _currentProjectId;

  TaskBloc({required this.taskRepository}) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<CreateTask>(_onCreateTask);
    on<CreateTaskWithSubtasks>(_onCreateTaskWithSubtasks);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<AssignUsers>(_onAssignUsers);
    on<LoadSubtasks>(_onLoadSubtasks);
    on<CreateSubtask>(_onCreateSubtask);
    on<UpdateSubtask>(_onUpdateSubtask);
    on<DeleteSubtask>(_onDeleteSubtask);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    _currentProjectId = event.projectId;

    try {
      final tasks = await taskRepository.getTasksByProject(event.projectId);

      // Load subtasks for all tasks
      final subtasksByTask = <String, List<Subtask>>{};
      for (final task in tasks) {
        subtasksByTask[task.id] = await taskRepository.getSubtasksByTask(
          task.id,
        );
      }

      emit(TasksLoaded(tasks: tasks, subtasksByTask: subtasksByTask));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreateTask(CreateTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.createTask(event.task);
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onCreateTaskWithSubtasks(
    CreateTaskWithSubtasks event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final created = await taskRepository.createTask(event.task);
      // create subtasks with the real task id
      for (final sub in event.subtasks) {
        final subToCreate = Subtask(
          id: '',
          taskId: created.id,
          title: sub.title,
          status: sub.status,
          assigneeId: sub.assigneeId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await taskRepository.createSubtask(subToCreate);
      }
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.updateTask(event.task);
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.deleteTask(event.taskId);
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onAssignUsers(
    AssignUsers event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskRepository.assignUsers(event.taskId, event.userIds);
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onLoadSubtasks(
    LoadSubtasks event,
    Emitter<TaskState> emit,
  ) async {
    if (state is TasksLoaded) {
      try {
        final subtasks = await taskRepository.getSubtasksByTask(event.taskId);
        final currentState = state as TasksLoaded;
        final updatedSubtasksByTask = Map<String, List<Subtask>>.from(
          currentState.subtasksByTask,
        );
        updatedSubtasksByTask[event.taskId] = subtasks;

        emit(currentState.copyWith(subtasksByTask: updatedSubtasksByTask));
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
  }

  Future<void> _onCreateSubtask(
    CreateSubtask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskRepository.createSubtask(event.subtask);
      add(LoadSubtasks(event.subtask.taskId));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateSubtask(
    UpdateSubtask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskRepository.updateSubtask(event.subtask);
      add(LoadSubtasks(event.subtask.taskId));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteSubtask(
    DeleteSubtask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskRepository.deleteSubtask(event.subtaskId);
      if (_currentProjectId != null) {
        add(LoadTasks(_currentProjectId!));
      }
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }
}
