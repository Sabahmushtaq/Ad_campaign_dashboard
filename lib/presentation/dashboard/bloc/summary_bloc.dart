import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/dashboard/entities/summary_metrics.dart';
import '../../../domain/dashboard/repositories/dashboard_repository.dart';

part 'summary_event.dart';
part 'summary_state.dart';

class SummaryBloc extends Bloc<SummaryEvent, SummaryState> {
  final DashboardRepository repository;

  SummaryBloc({required this.repository}) : super(SummaryInitial()) {
    on<FetchSummaryEvent>(_onFetchSummary);
  }

  Future<void> _onFetchSummary(FetchSummaryEvent event, Emitter<SummaryState> emit) async {
    emit(SummaryLoading());
    final result = await repository.getSummary(event.range);
    result.fold(
      (failure) => emit(const SummaryError("Unable to load spend summary.")),
      (summary) {
        emit(SummaryLoaded(
          summary: summary,
          currentRange: event.range,
        ));
      },
    );
  }
}
