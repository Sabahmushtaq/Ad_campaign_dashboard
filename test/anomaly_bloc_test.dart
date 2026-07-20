import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ad_campaign_performance_dashboard/core/utils/notification_service.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/anomaly.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/campaign.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/daily_metric.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/forecast.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/summary_metrics.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/repositories/dashboard_repository.dart';
import 'package:ad_campaign_performance_dashboard/presentation/dashboard/bloc/anomaly_bloc.dart';
import 'package:ad_campaign_performance_dashboard/core/error/failures.dart';

class MockNotificationService extends NotificationService {
  int callCount = 0;
  int? lastId;
  String? lastTitle;
  String? lastBody;

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    callCount++;
    lastId = id;
    lastTitle = title;
    lastBody = body;
  }
}

class MockAnomalyRepository implements DashboardRepository {
  List<Anomaly> mockAnomalies = [];

  @override
  Future<Either<Failure, List<LiveCampaignMetric>>> getLiveMetrics() async {
    return const Right([
      LiveCampaignMetric(
        id: 'camp_001',
        impressionsLastHour: 1000,
        clicksLastHour: 50,
        spendLastHour: 20,
        ctrLastHour: 0.05,
      )
    ]);
  }

  @override
  Future<Either<Failure, List<Anomaly>>> detectAnomalies(List<LiveCampaignMetric> metrics) async {
    return Right(mockAnomalies);
  }

  @override
  Future<Either<Failure, List<Campaign>>> getCampaigns() async => throw UnimplementedError();
  @override
  Future<Either<Failure, Campaign>> getCampaignById(String id) async => throw UnimplementedError();
  @override
  Future<Either<Failure, List<DailyMetric>>> getCampaignHistory(String id) async => throw UnimplementedError();
  @override
  Future<Either<Failure, ForecastResponse>> getForecast(String id, List<DailyMetric> history) async => throw UnimplementedError();
  @override
  Future<Either<Failure, SummaryMetrics>> getSummary(String range) async => throw UnimplementedError();
}

void main() {
  late AnomalyBloc bloc;
  late MockAnomalyRepository mockRepository;
  late MockNotificationService mockNotificationService;

  setUp(() {
    mockRepository = MockAnomalyRepository();
    mockNotificationService = MockNotificationService();
    bloc = AnomalyBloc(
      repository: mockRepository,
      notificationService: mockNotificationService,
    );
  });

  tearDown(() {
    bloc.close();
  });

  test('should trigger showNotification when a new anomaly is detected', () async {
    final testAnomaly = Anomaly(
      id: 'anom_001',
      campaignId: 'camp_001',
      campaignName: 'Ramadan Mega Sale',
      detectedAt: DateTime.now().toIso8601String(),
      type: 'spike',
      severity: 'high',
      metric: 'spend',
      actualValue: 500,
      expectedValue: 100,
      deviationPercent: 400.0,
      message: 'Spend spike detected in last hour.',
    );
    mockRepository.mockAnomalies = [testAnomaly];

    bloc.add(FetchAnomalyAlertsEvent());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        AnomalyLoading(),
        AnomalyLoaded([testAnomaly]),
      ]),
    );

    expect(mockNotificationService.callCount, equals(1));
    expect(mockNotificationService.lastTitle, contains('Ramadan Mega Sale'));
    expect(mockNotificationService.lastBody, equals('Spend spike detected in last hour.'));
  });

  test('should NOT trigger duplicate notification for the same anomaly ID', () async {
    final testAnomaly = Anomaly(
      id: 'anom_001',
      campaignId: 'camp_001',
      campaignName: 'Ramadan Mega Sale',
      detectedAt: DateTime.now().toIso8601String(),
      type: 'spike',
      severity: 'high',
      metric: 'spend',
      actualValue: 500,
      expectedValue: 100,
      deviationPercent: 400.0,
      message: 'Spend spike detected in last hour.',
    );
    mockRepository.mockAnomalies = [testAnomaly];

    // First fetch
    bloc.add(FetchAnomalyAlertsEvent());
    await bloc.stream.firstWhere((state) => state is AnomalyLoaded);
    expect(mockNotificationService.callCount, equals(1));

    // Second fetch with same anomaly ID
    bloc.add(FetchAnomalyAlertsEvent());
    await Future.delayed(const Duration(milliseconds: 100));
    // Call count should still be 1 (deduplicated)
    expect(mockNotificationService.callCount, equals(1));
  });
}
