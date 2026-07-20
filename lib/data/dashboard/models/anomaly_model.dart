import '../../../domain/dashboard/entities/anomaly.dart';

class AnomalyModel extends Anomaly {
  const AnomalyModel({
    required super.id,
    required super.campaignId,
    required super.campaignName,
    required super.detectedAt,
    required super.type,
    required super.severity,
    required super.metric,
    required super.actualValue,
    required super.expectedValue,
    required super.deviationPercent,
    required super.message,
  });

  factory AnomalyModel.fromJson(Map<String, dynamic> json) {
    return AnomalyModel(
      id: json['id'] as String,
      campaignId: json['campaign_id'] as String,
      campaignName: json['campaign_name'] as String,
      detectedAt: json['detected_at'] as String,
      type: json['type'] as String,
      severity: json['severity'] as String,
      metric: json['metric'] as String,
      actualValue: (json['actual_value'] as num).toDouble(),
      expectedValue: (json['expected_value'] as num).toDouble(),
      deviationPercent: (json['deviation_percent'] as num).toDouble(),
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campaign_id': campaignId,
      'campaign_name': campaignName,
      'detected_at': detectedAt,
      'type': type,
      'severity': severity,
      'metric': metric,
      'actual_value': actualValue,
      'expected_value': expectedValue,
      'deviation_percent': deviationPercent,
      'message': message,
    };
  }
}

class LiveCampaignMetricModel extends LiveCampaignMetric {
  const LiveCampaignMetricModel({
    required super.id,
    required super.impressionsLastHour,
    required super.clicksLastHour,
    required super.spendLastHour,
    required super.ctrLastHour,
  });

  factory LiveCampaignMetricModel.fromJson(Map<String, dynamic> json) {
    return LiveCampaignMetricModel(
      id: json['id'] as String,
      impressionsLastHour: (json['impressions_last_hour'] as num).toInt(),
      clicksLastHour: (json['clicks_last_hour'] as num).toInt(),
      spendLastHour: (json['spend_last_hour'] as num).toDouble(),
      ctrLastHour: (json['ctr_last_hour'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'impressions_last_hour': impressionsLastHour,
      'clicks_last_hour': clicksLastHour,
      'spend_last_hour': spendLastHour,
      'ctr_last_hour': ctrLastHour,
    };
  }
}
