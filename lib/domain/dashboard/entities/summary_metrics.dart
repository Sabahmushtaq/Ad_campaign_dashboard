import 'package:equatable/equatable.dart';

class ChannelSummary extends Equatable {
  final String channel;
  final double spend;
  final int impressions;
  final int clicks;

  const ChannelSummary({
    required this.channel,
    required this.spend,
    required this.impressions,
    required this.clicks,
  });

  @override
  List<Object?> get props => [channel, spend, impressions, clicks];
}

class TopCampaignSummary extends Equatable {
  final String id;
  final String name;
  final double ctr;
  final double spend;

  const TopCampaignSummary({
    required this.id,
    required this.name,
    required this.ctr,
    required this.spend,
  });

  @override
  List<Object?> get props => [id, name, ctr, spend];
}

class SummaryMetrics extends Equatable {
  final String range;
  final double totalSpend;
  final int totalImpressions;
  final int totalClicks;
  final double overallCtr;
  final List<ChannelSummary> byChannel;
  final List<TopCampaignSummary> topCampaigns;

  const SummaryMetrics({
    required this.range,
    required this.totalSpend,
    required this.totalImpressions,
    required this.totalClicks,
    required this.overallCtr,
    required this.byChannel,
    required this.topCampaigns,
  });

  @override
  List<Object?> get props => [
        range,
        totalSpend,
        totalImpressions,
        totalClicks,
        overallCtr,
        byChannel,
        topCampaigns,
      ];
}
