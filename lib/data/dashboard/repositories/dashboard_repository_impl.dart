import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/failures.dart';
import '../../../domain/dashboard/entities/anomaly.dart';
import '../../../domain/dashboard/entities/campaign.dart';
import '../../../domain/dashboard/entities/daily_metric.dart';
import '../../../domain/dashboard/entities/forecast.dart';
import '../../../domain/dashboard/entities/summary_metrics.dart';
import '../../../domain/dashboard/repositories/dashboard_repository.dart';
import '../datasource/dashboard_remote_data_source.dart';
import '../models/campaign_model.dart';
import '../models/daily_metric_model.dart';
import '../models/anomaly_model.dart';

const String _cachedCampaignsKey = 'CACHED_CAMPAIGNS';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;
  final SharedPreferences sharedPreferences;

  DashboardRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPreferences,
  });

  @override
  Future<Either<Failure, List<Campaign>>> getCampaigns() async {
    try {
      final remoteCampaigns = await remoteDataSource.getCampaigns();
      
      // Cache the result
      final campaignsJsonList = remoteCampaigns.map((e) => e.toJson()).toList();
      await sharedPreferences.setString(_cachedCampaignsKey, jsonEncode(campaignsJsonList));
      
      return Right(remoteCampaigns);
    } catch (e) {
      // Try to load cached data
      final cachedString = sharedPreferences.getString(_cachedCampaignsKey);
      if (cachedString != null) {
        try {
          final List<dynamic> jsonList = jsonDecode(cachedString) as List<dynamic>;
          final cachedCampaigns = jsonList.map((e) => CampaignModel.fromJson(e as Map<String, dynamic>)).toList();
          return Right(cachedCampaigns);
        } catch (_) {
          return Left(CacheFailure());
        }
      }
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, Campaign>> getCampaignById(String id) async {
    try {
      final campaign = await remoteDataSource.getCampaignById(id);
      return Right(campaign);
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<DailyMetric>>> getCampaignHistory(String id) async {
    try {
      final history = await remoteDataSource.getCampaignHistory(id);
      return Right(history);
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, ForecastResponse>> getForecast(String id, List<DailyMetric> history) async {
    try {
      final historyModels = history.map((e) => DailyMetricModel(
        date: e.date,
        impressions: e.impressions,
        clicks: e.clicks,
        ctr: e.ctr,
      )).toList();
      final forecast = await remoteDataSource.getForecast(id, historyModels);
      return Right(forecast);
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, SummaryMetrics>> getSummary(String range) async {
    try {
      final summary = await remoteDataSource.getSummary(range);
      return Right(summary);
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<Anomaly>>> detectAnomalies(List<LiveCampaignMetric> metrics) async {
    try {
      final metricModels = metrics.map((e) => LiveCampaignMetricModel(
        id: e.id,
        impressionsLastHour: e.impressionsLastHour,
        clicksLastHour: e.clicksLastHour,
        spendLastHour: e.spendLastHour,
        ctrLastHour: e.ctrLastHour,
      )).toList();
      final anomalies = await remoteDataSource.detectAnomalies(metricModels);
      return Right(anomalies);
    } catch (_) {
      return Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, List<LiveCampaignMetric>>> getLiveMetrics() async {
    try {
      final liveMetrics = await remoteDataSource.getLiveMetrics();
      return Right(liveMetrics);
    } catch (_) {
      return Left(ServerFailure());
    }
  }
}
