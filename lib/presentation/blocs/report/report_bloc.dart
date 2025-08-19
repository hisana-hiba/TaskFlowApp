import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/project_report.dart';
import '../../../domain/repositories/report_repository.dart';

// Events
abstract class ReportEvent extends Equatable {
  const ReportEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadProjectReport extends ReportEvent {
  final String projectId;
  
  const LoadProjectReport(this.projectId);
  
  @override
  List<Object?> get props => [projectId];
}

// States
abstract class ReportState extends Equatable {
  const ReportState();
  
  @override
  List<Object?> get props => [];
}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportLoaded extends ReportState {
  final ProjectReport report;
  
  const ReportLoaded(this.report);
  
  @override
  List<Object?> get props => [report];
}

class ReportError extends ReportState {
  final String message;
  
  const ReportError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Bloc
class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository reportRepository;
  
  ReportBloc({required this.reportRepository}) : super(ReportInitial()) {
    on<LoadProjectReport>(_onLoadProjectReport);
  }
  
  Future<void> _onLoadProjectReport(
    LoadProjectReport event,
    Emitter<ReportState> emit,
  ) async {
    emit(ReportLoading());
    
    try {
      final report = await reportRepository.getProjectReport(event.projectId);
      emit(ReportLoaded(report));
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }
}