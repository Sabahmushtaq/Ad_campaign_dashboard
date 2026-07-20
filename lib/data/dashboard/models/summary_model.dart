import '../../../domain/dashboard/entities/summary_metrics.dart';

class ChannelSummaryModel extends ChannelSummary {
  const ChannelSummaryModel({
    required super.channel,
    required super.spend,
    required super.impressions,
    required super.clicks,
  });

  factory ChannelSummaryModel.fromJson(Map<String, dynamic> json) {
    return ChannelSummaryModel(
      channel: json['channel'] as String,
      spend: (json['spend'] as num).toDouble(),
      impressions: (json['impressions'] as num).toInt(),
      clicks: (json['clicks'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channel': channel,
      'spend': spend,
      'impressions': impressions,
      'clicks': clicks,
    };
  }
}

class TopCampaignSummaryModel extends TopCampaignSummary {
  const TopCampaignSummaryModel({
    required super.id,
    required super.name,
    required super.ctr,
    required super.spend,
  });

  factory TopCampaignSummaryModel.fromJson(Map<String, dynamic> json) {
    return TopCampaignSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      ctr: (json['ctr'] as num).toDouble(),
      spend: (json['spend'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ctr': ctr,
      'spend': spend,
    };
  }
}

class SummaryMetricsModel extends SummaryMetrics {
  const SummaryMetricsModel({
    required super.range,
    required super.totalSpend,
    required super.totalImpressions,
    required super.totalClicks,
    required super.overallCtr,
    required super.byChannel,
    required super.topCampaigns,
  });

  factory SummaryMetricsModel.fromJson(Map<String, dynamic> json, String range) {
    final summaryObj = json['summary'] as Map<String, dynamic>;
    return SummaryMetricsModel(
      range: range,
      totalSpend: (summaryObj['total_spend'] as num).toDouble(),
      totalImpressions: (summaryObj['total_impressions'] as num).toInt(),
      totalClicks: (summaryObj['total_clicks'] as num).toInt(),
      overallCtr: (summaryObj['overall_ctr'] as num).toDouble(),
      byChannel: (summaryObj['by_channel'] as List<dynamic>)
          .map((e) => ChannelSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topCampaigns: (summaryObj['top_campaigns'] as List<dynamic>)
          .map((e) => TopCampaignSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
