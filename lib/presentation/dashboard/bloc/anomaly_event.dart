part of 'anomaly_bloc.dart';

abstract class AnomalyEvent extends Equatable {
  const AnomalyEvent();
  @override
  List<Object?> get props => [];
}

class StartAnomalyPollingEvent extends AnomalyEvent {}

class FetchAnomalyAlertsEvent extends AnomalyEvent {}

class StopAnomalyPollingEvent extends AnomalyEvent {}
