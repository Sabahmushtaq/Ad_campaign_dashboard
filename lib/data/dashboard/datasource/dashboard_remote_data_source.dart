import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/campaign_model.dart';
import '../models/daily_metric_model.dart';
import '../models/forecast_model.dart';
import '../models/summary_model.dart';
import '../models/anomaly_model.dart';

abstract class DashboardRemoteDataSource {
  Future<List<CampaignModel>> getCampaigns();
  Future<CampaignModel> getCampaignById(String id);
  Future<List<DailyMetricModel>> getCampaignHistory(String id);
  Future<ForecastResponseModel> getForecast(String id, List<DailyMetricModel> history);
  Future<SummaryMetricsModel> getSummary(String range);
  Future<List<AnomalyModel>> detectAnomalies(List<LiveCampaignMetricModel> metrics);
  Future<List<LiveCampaignMetricModel>> getLiveMetrics();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final Dio dio;

  DashboardRemoteDataSourceImpl({required this.dio});

  Map<String, dynamic> _parseResponseData(dynamic data) {
    if (data is String) {
      return jsonDecode(data) as Map<String, dynamic>;
    } else if (data is Map<String, dynamic>) {
      return data;
    } else {
      return Map<String, dynamic>.from(data as Map);
    }
  }

  @override
  Future<List<CampaignModel>> getCampaigns() async {
    final response = await dio.get('/campaigns');
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      final list = data['campaigns'] as List<dynamic>;
      return list.map((e) => CampaignModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load campaigns');
    }
  }

  @override
  Future<CampaignModel> getCampaignById(String id) async {
    final response = await dio.get('/campaigns/$id');
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      return CampaignModel.fromJson(data['campaign'] as Map<String, dynamic>);
    } else {
      throw Exception('Failed to load campaign detail');
    }
  }

  @override
  Future<List<DailyMetricModel>> getCampaignHistory(String id) async {
    final response = await dio.get('/campaigns/$id/history');
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      final list = data['history'] as List<dynamic>;
      return list.map((e) => DailyMetricModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load campaign history');
    }
  }

  @override
  Future<ForecastResponseModel> getForecast(String id, List<DailyMetricModel> history) async {
    final response = await dio.post(
      '/forecast/ctr',
      data: {
        'campaign_id': id,
        'history': history.map((e) => e.toJson()).toList(),
        'horizon_days': 7,
      },
    );
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      return ForecastResponseModel.fromJson(data);
    } else {
      throw Exception('Failed to forecast CTR');
    }
  }

  @override
  Future<SummaryMetricsModel> getSummary(String range) async {
    final response = await dio.get('/campaigns/summary', queryParameters: {'range': range});
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      return SummaryMetricsModel.fromJson(data, range);
    } else {
      throw Exception('Failed to load summary');
    }
  }

  @override
  Future<List<AnomalyModel>> detectAnomalies(List<LiveCampaignMetricModel> metrics) async {
    final response = await dio.post(
      '/anomaly/detect',
      data: {
        'timestamp': DateTime.now().toIso8601String(),
        'campaigns': metrics.map((e) => e.toJson()).toList(),
      },
    );
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      final list = data['anomalies'] as List<dynamic>;
      return list.map((e) => AnomalyModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to detect anomalies');
    }
  }

  @override
  Future<List<LiveCampaignMetricModel>> getLiveMetrics() async {
    final response = await dio.get('/campaigns/metrics/live');
    if (response.statusCode == 200) {
      final data = _parseResponseData(response.data);
      final list = data['campaigns'] as List<dynamic>;
      return list.map((e) => LiveCampaignMetricModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Failed to load live metrics');
    }
  }
}
