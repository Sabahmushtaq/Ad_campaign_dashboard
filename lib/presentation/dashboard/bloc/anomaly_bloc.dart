import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/notification_service.dart';
import '../../../domain/dashboard/entities/anomaly.dart';
import '../../../domain/dashboard/repositories/dashboard_repository.dart';

part 'anomaly_event.dart';
part 'anomaly_state.dart';

class AnomalyBloc extends Bloc<AnomalyEvent, AnomalyState> {
  final DashboardRepository repository;
  final NotificationService notificationService;
  Timer? _pollingTimer;
  final Set<String> _notifiedAnomalyIds = {};

  AnomalyBloc({
    required this.repository,
    required this.notificationService,
  }) : super(AnomalyInitial()) {
    on<StartAnomalyPollingEvent>(_onStartPolling);
    on<FetchAnomalyAlertsEvent>(_onFetchAlerts);
    on<StopAnomalyPollingEvent>(_onStopPolling);
  }

  void _onStartPolling(StartAnomalyPollingEvent event, Emitter<AnomalyState> emit) {
    _pollingTimer?.cancel();
    add(FetchAnomalyAlertsEvent());
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      add(FetchAnomalyAlertsEvent());
    });
  }

  Future<void> _onFetchAlerts(FetchAnomalyAlertsEvent event, Emitter<AnomalyState> emit) async {
    if (state is AnomalyInitial) {
      emit(AnomalyLoading());
    }

    final liveMetricsResult = await repository.getLiveMetrics();

    await liveMetricsResult.fold(
      (failure) async {
        emit(const AnomalyError("Failed to fetch live metrics snapshot."));
      },
      (liveMetrics) async {
        final anomalyResult = await repository.detectAnomalies(liveMetrics);

        anomalyResult.fold(
          (failure) {
            emit(const AnomalyError("Failed to run anomaly detection."));
          },
          (anomalies) {
            for (var anomaly in anomalies) {
              if (!_notifiedAnomalyIds.contains(anomaly.id)) {
                _notifiedAnomalyIds.add(anomaly.id);
                notificationService.showNotification(
                  id: anomaly.id.hashCode,
                  title: "⚠️ Anomaly Alert: ${anomaly.campaignName}",
                  body: anomaly.message,
                );
              }
            }
            emit(AnomalyLoaded(anomalies));
          },
        );
      },
    );
  }

  void _onStopPolling(StopAnomalyPollingEvent event, Emitter<AnomalyState> emit) {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
