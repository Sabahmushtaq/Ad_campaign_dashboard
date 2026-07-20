import '../../../domain/dashboard/entities/daily_metric.dart';

class DailyMetricModel extends DailyMetric {
  const DailyMetricModel({
    required super.date,
    required super.impressions,
    required super.clicks,
    required super.ctr,
  });

  factory DailyMetricModel.fromJson(Map<String, dynamic> json) {
    return DailyMetricModel(
      date: json['date'] as String,
      impressions: (json['impressions'] as num).toInt(),
      clicks: (json['clicks'] as num).toInt(),
      ctr: (json['ctr'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'impressions': impressions,
      'clicks': clicks,
      'ctr': ctr,
    };
  }
}
