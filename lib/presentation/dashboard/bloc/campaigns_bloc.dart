import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/dashboard/entities/campaign.dart';
import '../../../domain/dashboard/repositories/dashboard_repository.dart';

part 'campaigns_event.dart';
part 'campaigns_state.dart';

class CampaignsBloc extends Bloc<CampaignsEvent, CampaignsState> {
  final DashboardRepository repository;

  CampaignsBloc({required this.repository}) : super(CampaignsInitial()) {
    on<FetchCampaignsEvent>(_onFetchCampaigns);
    on<FilterCampaignsEvent>(_onFilterCampaigns);
  }

  Future<void> _onFetchCampaigns(FetchCampaignsEvent event, Emitter<CampaignsState> emit) async {
    if (!event.isRefresh) {
      emit(CampaignsLoading());
    }
    final result = await repository.getCampaigns();
    result.fold(
      (failure) => emit(const CampaignsError("Unable to fetch campaigns. Please try again.")),
      (campaigns) {
        emit(CampaignsLoaded(
          allCampaigns: campaigns,
          filteredCampaigns: campaigns,
          currentFilter: 'All',
        ));
      },
    );
  }

  void _onFilterCampaigns(FilterCampaignsEvent event, Emitter<CampaignsState> emit) {
    final currentState = state;
    if (currentState is CampaignsLoaded) {
      if (event.status == 'All') {
        emit(CampaignsLoaded(
          allCampaigns: currentState.allCampaigns,
          filteredCampaigns: currentState.allCampaigns,
          currentFilter: 'All',
        ));
      } else {
        final filtered = currentState.allCampaigns
            .where((c) => c.status.toLowerCase() == event.status.toLowerCase())
            .toList();
        emit(CampaignsLoaded(
          allCampaigns: currentState.allCampaigns,
          filteredCampaigns: filtered,
          currentFilter: event.status,
        ));
      }
    }
  }
}
