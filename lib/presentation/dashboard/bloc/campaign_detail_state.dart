part of 'campaign_detail_bloc.dart';

abstract class CampaignDetailState extends Equatable {
  const CampaignDetailState();
  @override
  List<Object?> get props => [];
}

class CampaignDetailInitial extends CampaignDetailState {}

class CampaignDetailLoading extends CampaignDetailState {}

class CampaignDetailLoaded extends CampaignDetailState {
  final Campaign campaign;
  final List<DailyMetric> history;
  final ForecastResponse forecastResponse;

  const CampaignDetailLoaded({
    required this.campaign,
    required this.history,
    required this.forecastResponse,
  });

  @override
  List<Object?> get props => [campaign, history, forecastResponse];
}

class CampaignDetailError extends CampaignDetailState {
  final String message;
  const CampaignDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
