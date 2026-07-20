part of 'campaigns_bloc.dart';

abstract class CampaignsState extends Equatable {
  const CampaignsState();
  @override
  List<Object?> get props => [];
}

class CampaignsInitial extends CampaignsState {}

class CampaignsLoading extends CampaignsState {}

class CampaignsLoaded extends CampaignsState {
  final List<Campaign> allCampaigns;
  final List<Campaign> filteredCampaigns;
  final String currentFilter;

  const CampaignsLoaded({
    required this.allCampaigns,
    required this.filteredCampaigns,
    required this.currentFilter,
  });

  @override
  List<Object?> get props => [allCampaigns, filteredCampaigns, currentFilter];
}

class CampaignsError extends CampaignsState {
  final String message;
  const CampaignsError(this.message);

  @override
  List<Object?> get props => [message];
}
