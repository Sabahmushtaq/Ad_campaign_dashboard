part of 'campaign_detail_bloc.dart';

abstract class CampaignDetailEvent extends Equatable {
  const CampaignDetailEvent();
  @override
  List<Object?> get props => [];
}

class FetchCampaignDetailEvent extends CampaignDetailEvent {
  final String campaignId;
  const FetchCampaignDetailEvent(this.campaignId);

  @override
  List<Object?> get props => [campaignId];
}
