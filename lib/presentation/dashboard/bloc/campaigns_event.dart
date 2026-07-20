part of 'campaigns_bloc.dart';

abstract class CampaignsEvent extends Equatable {
  const CampaignsEvent();
  @override
  List<Object?> get props => [];
}

class FetchCampaignsEvent extends CampaignsEvent {
  final bool isRefresh;
  const FetchCampaignsEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

class FilterCampaignsEvent extends CampaignsEvent {
  final String status; // 'All', 'Active', 'Paused', 'Ended'
  const FilterCampaignsEvent(this.status);

  @override
  List<Object?> get props => [status];
}
