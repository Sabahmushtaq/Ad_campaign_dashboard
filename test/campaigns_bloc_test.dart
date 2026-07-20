import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/campaign.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/daily_metric.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/forecast.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/summary_metrics.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/entities/anomaly.dart';
import 'package:ad_campaign_performance_dashboard/domain/dashboard/repositories/dashboard_repository.dart';
import 'package:ad_campaign_performance_dashboard/presentation/dashboard/bloc/campaigns_bloc.dart';
import 'package:ad_campaign_performance_dashboard/core/error/failures.dart';

class MockDashboardRepository implements DashboardRepository {
  List<Campaign> campaigns = [];
  bool shouldFail = false;

  @override
  Future<Either<Failure, List<Campaign>>> getCampaigns() async {
    if (shouldFail) {
      return Left(ServerFailure());
    }
    return Right(campaigns);
  }

  @override
  Future<Either<Failure, Campaign>> getCampaignById(String id) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, List<DailyMetric>>> getCampaignHistory(String id) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, ForecastResponse>> getForecast(String id, List<DailyMetric> history) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, SummaryMetrics>> getSummary(String range) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, List<Anomaly>>> detectAnomalies(List<LiveCampaignMetric> metrics) async {
    throw UnimplementedError();
  }

  @override
  Future<Either<Failure, List<LiveCampaignMetric>>> getLiveMetrics() async {
    throw UnimplementedError();
  }
}

void main() {
  late CampaignsBloc bloc;
  late MockDashboardRepository mockRepository;

  setUp(() {
    mockRepository = MockDashboardRepository();
    bloc = CampaignsBloc(repository: mockRepository);
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be CampaignsInitial', () {
    expect(bloc.state, equals(CampaignsInitial()));
  });

  test('should emit [CampaignsLoading, CampaignsLoaded] when fetch is successful', () async {
    final testCampaigns = [
      const Campaign(
        id: 'camp_001',
        name: 'Test Campaign',
        status: 'Active',
        objective: 'Conversion',
        channel: 'Social',
        budget: 1000,
        spend: 500,
        impressions: 10000,
        clicks: 500,
        ctr: 0.05,
        budgetUtilization: 50.0,
        startDate: '2025-01-01',
        endDate: '2025-01-31',
        currency: 'USD',
        thumbnail: '',
      )
    ];
    mockRepository.campaigns = testCampaigns;

    expectLater(
      bloc.stream,
      emitsInOrder([
        CampaignsLoading(),
        CampaignsLoaded(
          allCampaigns: testCampaigns,
          filteredCampaigns: testCampaigns,
          currentFilter: 'All',
        ),
      ]),
    );

    bloc.add(const FetchCampaignsEvent());
  });

  test('should emit [CampaignsLoading, CampaignsError] when fetch fails', () async {
    mockRepository.shouldFail = true;

    expectLater(
      bloc.stream,
      emitsInOrder([
        CampaignsLoading(),
        const CampaignsError("Unable to fetch campaigns. Please try again."),
      ]),
    );

    bloc.add(const FetchCampaignsEvent());
  });
}
