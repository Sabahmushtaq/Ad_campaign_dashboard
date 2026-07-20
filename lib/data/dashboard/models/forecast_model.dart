import '../../../domain/dashboard/entities/forecast.dart';

class ForecastPointModel extends ForecastPoint {
  const ForecastPointModel({
    required super.date,
    required super.predictedCtr,
    required super.lowerBound,
    required super.upperBound,
  });

  factory ForecastPointModel.fromJson(Map<String, dynamic> json) {
    return ForecastPointModel(
      date: json['date'] as String,
      predictedCtr: (json['predicted_ctr'] as num).toDouble(),
      lowerBound: (json['lower_bound'] as num).toDouble(),
      upperBound: (json['upper_bound'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'predicted_ctr': predictedCtr,
      'lower_bound': lowerBound,
      'upper_bound': upperBound,
    };
  }
}

class RecommendationModel extends Recommendation {
  const RecommendationModel({
    required super.trend,
    required super.changePercent,
    required super.message,
    required super.suggestedDailyBudget,
  });

  factory RecommendationModel.fromJson(Map<String, dynamic> json) {
    return RecommendationModel(
      trend: json['trend'] as String? ?? '',
      changePercent: (json['change_percent'] as num? ?? 0.0).toDouble(),
      message: json['message'] as String? ?? '',
      suggestedDailyBudget: (json['suggested_daily_budget'] as num? ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trend': trend,
      'change_percent': changePercent,
      'message': message,
      'suggested_daily_budget': suggestedDailyBudget,
    };
  }
}

class ForecastResponseModel extends ForecastResponse {
  const ForecastResponseModel({
    required super.campaignId,
    required super.horizonDays,
    required super.model,
    required super.generatedAt,
    required super.forecast,
    required super.recommendation,
  });

  factory ForecastResponseModel.fromJson(Map<String, dynamic> json) {
    return ForecastResponseModel(
      campaignId: json['campaign_id'] as String,
      horizonDays: (json['horizon_days'] as num).toInt(),
      model: json['model'] as String? ?? '',
      generatedAt: json['generated_at'] as String? ?? '',
      forecast: (json['forecast'] as List<dynamic>)
          .map((e) => ForecastPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendation: RecommendationModel.fromJson(json['recommendation'] as Map<String, dynamic>),
    );
  }
}
