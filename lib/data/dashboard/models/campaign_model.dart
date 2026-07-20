import '../../../domain/dashboard/entities/campaign.dart';

class TargetAudienceModel extends TargetAudience {
  const TargetAudienceModel({
    required super.ageRange,
    required super.regions,
    required super.interests,
  });

  factory TargetAudienceModel.fromJson(Map<String, dynamic> json) {
    return TargetAudienceModel(
      ageRange: json['age_range'] as String? ?? '',
      regions: (json['regions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      interests: (json['interests'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'age_range': ageRange,
      'regions': regions,
      'interests': interests,
    };
  }
}

class CampaignModel extends Campaign {
  const CampaignModel({
    required super.id,
    required super.name,
    required super.status,
    required super.objective,
    required super.channel,
    required super.budget,
    required super.spend,
    required super.impressions,
    required super.clicks,
    required super.ctr,
    required super.budgetUtilization,
    required super.startDate,
    required super.endDate,
    required super.currency,
    required super.thumbnail,
    super.conversions,
    super.costPerClick,
    super.costPerConversion,
    super.targetAudience,
    super.dailyBudget,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      objective: json['objective'] as String,
      channel: json['channel'] as String,
      budget: (json['budget'] as num).toDouble(),
      spend: (json['spend'] as num).toDouble(),
      impressions: (json['impressions'] as num).toInt(),
      clicks: (json['clicks'] as num).toInt(),
      ctr: (json['ctr'] as num).toDouble(),
      budgetUtilization: (json['budget_utilization'] as num).toDouble(),
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      currency: json['currency'] as String,
      thumbnail: json['thumbnail'] as String? ?? '',
      conversions: (json['conversions'] as num?)?.toInt(),
      costPerClick: (json['cost_per_click'] as num?)?.toDouble(),
      costPerConversion: (json['cost_per_conversion'] as num?)?.toDouble(),
      targetAudience: json['target_audience'] != null
          ? TargetAudienceModel.fromJson(json['target_audience'] as Map<String, dynamic>)
          : null,
      dailyBudget: (json['daily_budget'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'objective': objective,
      'channel': channel,
      'budget': budget,
      'spend': spend,
      'impressions': impressions,
      'clicks': clicks,
      'ctr': ctr,
      'budget_utilization': budgetUtilization,
      'start_date': startDate,
      'end_date': endDate,
      'currency': currency,
      'thumbnail': thumbnail,
      'conversions': conversions,
      'cost_per_click': costPerClick,
      'cost_per_conversion': costPerConversion,
      'target_audience': (targetAudience as TargetAudienceModel?)?.toJson(),
      'daily_budget': dailyBudget,
    };
  }
}
