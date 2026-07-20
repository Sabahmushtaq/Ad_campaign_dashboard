import 'package:equatable/equatable.dart';

class DailyMetric extends Equatable {
  final String date;
  final int impressions;
  final int clicks;
  final double ctr;

  const DailyMetric({
    required this.date,
    required this.impressions,
    required this.clicks,
    required this.ctr,
  });

  @override
  List<Object?> get props => [date, impressions, clicks, ctr];
}
