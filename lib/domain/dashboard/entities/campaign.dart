import 'package:equatable/equatable.dart';

class TargetAudience extends Equatable {
  final String ageRange;
  final List<String> regions;
  final List<String> interests;

  const TargetAudience({
    required this.ageRange,
    required this.regions,
    required this.interests,
  });

  @override
  List<Object?> get props => [ageRange, regions, interests];
}

class Campaign extends Equatable {
  final String id;
  final String name;
  final String status;
  final String objective;
  final String channel;
  final double budget;
  final double spend;
  final int impressions;
  final int clicks;
  final double ctr;
  final double budgetUtilization;
  final String startDate;
  final String endDate;
  final String currency;
  final String thumbnail;
  final int? conversions;
  final double? costPerClick;
  final double? costPerConversion;
  final TargetAudience? targetAudience;
  final double? dailyBudget;

  const Campaign({
    required this.id,
    required this.name,
    required this.status,
    required this.objective,
    required this.channel,
    required this.budget,
    required this.spend,
    required this.impressions,
    required this.clicks,
    required this.ctr,
    required this.budgetUtilization,
    required this.startDate,
    required this.endDate,
    required this.currency,
    required this.thumbnail,
    this.conversions,
    this.costPerClick,
    this.costPerConversion,
    this.targetAudience,
    this.dailyBudget,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        status,
        objective,
        channel,
        budget,
        spend,
        impressions,
        clicks,
        ctr,
        budgetUtilization,
        startDate,
        endDate,
        currency,
        thumbnail,
        conversions,
        costPerClick,
        costPerConversion,
        targetAudience,
        dailyBudget,
      ];
}
