part of 'anomaly_bloc.dart';

abstract class AnomalyState extends Equatable {
  const AnomalyState();
  @override
  List<Object?> get props => [];
}

class AnomalyInitial extends AnomalyState {}

class AnomalyLoading extends AnomalyState {}

class AnomalyLoaded extends AnomalyState {
  final List<Anomaly> anomalies;
  const AnomalyLoaded(this.anomalies);

  @override
  List<Object?> get props => [anomalies];
}

class AnomalyError extends AnomalyState {
  final String message;
  const AnomalyError(this.message);

  @override
  List<Object?> get props => [message];
}
