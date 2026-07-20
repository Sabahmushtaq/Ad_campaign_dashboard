import 'package:equatable/equatable.dart';

class Anomaly extends Equatable {
  final String id;
  final String campaignId;
  final String campaignName;
  final String detectedAt;
  final String type;
  final String severity;
  final String metric;
  final double actualValue;
  final double expectedValue;
  final double deviationPercent;
  final String message;

  const Anomaly({
    required this.id,
    required this.campaignId,
    required this.campaignName,
    required this.detectedAt,
    required this.type,
    required this.severity,
    required this.metric,
    required this.actualValue,
    required this.expectedValue,
    required this.deviationPercent,
    required this.message,
  });

  @override
  List<Object?> get props => [
        id,
        campaignId,
        campaignName,
        detectedAt,
        type,
        severity,
        metric,
        actualValue,
        expectedValue,
        deviationPercent,
        message,
      ];
}

class LiveCampaignMetric extends Equatable {
  final String id;
  final int impressionsLastHour;
  final int clicksLastHour;
  final double spendLastHour;
  final double ctrLastHour;

  const LiveCampaignMetric({
    required this.id,
    required this.impressionsLastHour,
    required this.clicksLastHour,
    required this.spendLastHour,
    required this.ctrLastHour,
  });

  @override
  List<Object?> get props => [id, impressionsLastHour, clicksLastHour, spendLastHour, ctrLastHour];
}
