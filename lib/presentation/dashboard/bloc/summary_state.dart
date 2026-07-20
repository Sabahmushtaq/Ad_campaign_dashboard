part of 'summary_bloc.dart';

abstract class SummaryState extends Equatable {
  const SummaryState();
  @override
  List<Object?> get props => [];
}

class SummaryInitial extends SummaryState {}

class SummaryLoading extends SummaryState {}

class SummaryLoaded extends SummaryState {
  final SummaryMetrics summary;
  final String currentRange;

  const SummaryLoaded({
    required this.summary,
    required this.currentRange,
  });

  @override
  List<Object?> get props => [summary, currentRange];
}

class SummaryError extends SummaryState {
  final String message;
  const SummaryError(this.message);

  @override
  List<Object?> get props => [message];
}
