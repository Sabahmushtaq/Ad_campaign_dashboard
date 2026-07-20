import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/campaign.dart';
import '../entities/daily_metric.dart';
import '../entities/forecast.dart';
import '../entities/summary_metrics.dart';
import '../entities/anomaly.dart';

abstract class DashboardRepository {
  Future<Either<Failure, List<Campaign>>> getCampaigns();
  Future<Either<Failure, Campaign>> getCampaignById(String id);
  Future<Either<Failure, List<DailyMetric>>> getCampaignHistory(String id);
  Future<Either<Failure, ForecastResponse>> getForecast(String id, List<DailyMetric> history);
  Future<Either<Failure, SummaryMetrics>> getSummary(String range);
  Future<Either<Failure, List<Anomaly>>> detectAnomalies(List<LiveCampaignMetric> metrics);
  Future<Either<Failure, List<LiveCampaignMetric>>> getLiveMetrics();
}
