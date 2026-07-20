part of 'summary_bloc.dart';

abstract class SummaryEvent extends Equatable {
  const SummaryEvent();
  @override
  List<Object?> get props => [];
}

class FetchSummaryEvent extends SummaryEvent {
  final String range; // 'last_7_days', 'last_14_days', 'last_30_days'
  const FetchSummaryEvent(this.range);

  @override
  List<Object?> get props => [range];
}
