import 'package:equatable/equatable.dart';

class ForecastPoint extends Equatable {
  final String date;
  final double predictedCtr;
  final double lowerBound;
  final double upperBound;

  const ForecastPoint({
    required this.date,
    required this.predictedCtr,
    required this.lowerBound,
    required this.upperBound,
  });

  @override
  List<Object?> get props => [date, predictedCtr, lowerBound, upperBound];
}

class Recommendation extends Equatable {
  final String trend;
  final double changePercent;
  final String message;
  final double suggestedDailyBudget;

  const Recommendation({
    required this.trend,
    required this.changePercent,
    required this.message,
    required this.suggestedDailyBudget,
  });

  @override
  List<Object?> get props => [trend, changePercent, message, suggestedDailyBudget];
}

class ForecastResponse extends Equatable {
  final String campaignId;
  final int horizonDays;
  final String model;
  final String generatedAt;
  final List<ForecastPoint> forecast;
  final Recommendation recommendation;

  const ForecastResponse({
    required this.campaignId,
    required this.horizonDays,
    required this.model,
    required this.generatedAt,
    required this.forecast,
    required this.recommendation,
  });

  @override
  List<Object?> get props => [campaignId, horizonDays, model, generatedAt, forecast, recommendation];
}
