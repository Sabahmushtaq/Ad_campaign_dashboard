import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/dashboard/entities/campaign.dart';
import '../../../domain/dashboard/entities/daily_metric.dart';
import '../../../domain/dashboard/entities/forecast.dart';
import '../../../domain/dashboard/repositories/dashboard_repository.dart';

part 'campaign_detail_event.dart';
part 'campaign_detail_state.dart';

class CampaignDetailBloc extends Bloc<CampaignDetailEvent, CampaignDetailState> {
  final DashboardRepository repository;
  String campaignId = '';

  CampaignDetailBloc({required this.repository}) : super(CampaignDetailInitial()) {
    on<FetchCampaignDetailEvent>(_onFetchDetail);
  }

  Future<void> _onFetchDetail(FetchCampaignDetailEvent event, Emitter<CampaignDetailState> emit) async {
    campaignId = event.campaignId;
    emit(CampaignDetailLoading());
    
    // Fetch campaign detail
    final detailResult = await repository.getCampaignById(event.campaignId);
    
    // Wait for history
    final historyResult = await repository.getCampaignHistory(event.campaignId);

    // Fold results
    Campaign? campaign;
    List<DailyMetric>? history;

    detailResult.fold(
      (failure) => null,
      (c) => campaign = c,
    );

    historyResult.fold(
      (failure) => null,
      (h) => history = h,
    );

    if (campaign == null || history == null) {
      emit(const CampaignDetailError("Failed to fetch campaign details or CTR history."));
      return;
    }

    // Now send history to ML Forecast endpoint
    final forecastResult = await repository.getForecast(event.campaignId, history!);

    forecastResult.fold(
      (failure) => emit(const CampaignDetailError("Failed to fetch forecast from ML API.")),
      (forecastResponse) {
        emit(CampaignDetailLoaded(
          campaign: campaign!,
          history: history!,
          forecastResponse: forecastResponse,
        ));
      },
    );
  }
}
