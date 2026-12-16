import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/tiktok_app_events_service.dart';
import '../../../injection_container.dart';
import '../bloc/campaign_detail_bloc.dart';
import '../bloc/theme_cubit.dart';
import '../../../domain/dashboard/entities/campaign.dart';
import '../../../domain/dashboard/entities/daily_metric.dart';
import '../../../domain/dashboard/entities/forecast.dart';

class CampaignDetailPage extends StatelessWidget {
  final String campaignId;

  const CampaignDetailPage({super.key, required this.campaignId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<CampaignDetailBloc>()..add(FetchCampaignDetailEvent(campaignId)),
      child: BlocListener<CampaignDetailBloc, CampaignDetailState>(
        // Log TikTok ViewContent once, when the campaign has loaded.
        listenWhen: (previous, current) =>
            current is CampaignDetailLoaded && previous is! CampaignDetailLoaded,
        listener: (context, state) {
          if (state is CampaignDetailLoaded) _trackViewContent(state.campaign);
        },
        child: CampaignDetailView(campaignId: campaignId),
      ),
    );
  }

  void _trackViewContent(Campaign campaign) {
    sl<TikTokAppEventsService>().trackViewContent(
      description: 'Campaign detail viewed',
      currency: campaign.currency,
      value: campaign.spend,
      contentType: 'campaign',
      contents: [
        TikTokContent(
          contentId: campaign.id,
          contentName: campaign.name,
          contentCategory: campaign.channel,
          quantity: 1,
        ),
      ],
    );
  }
}

class CampaignDetailView extends StatelessWidget {
  final String campaignId;

  const CampaignDetailView({super.key, required this.campaignId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailBloc = context.read<CampaignDetailBloc>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campaign Forecast',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              context.watch<ThemeCubit>().state == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
        ],
      ),
      body: BlocBuilder<CampaignDetailBloc, CampaignDetailState>(
        builder: (context, state) {
          if (state is CampaignDetailLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          } else if (state is CampaignDetailLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCard(context, state.campaign),
                  const SizedBox(height: 16),
                  _buildChartCard(
                    context,
                    state.history,
                    state.forecastResponse.forecast,
                  ),
                  const SizedBox(height: 16),
                  _buildRecommendationCard(
                    context,
                    state.forecastResponse.recommendation,
                    state.campaign.currency,
                  ),
                ],
              ),
            );
          } else if (state is CampaignDetailError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        detailBloc.add(FetchCampaignDetailEvent(campaignId));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, Campaign campaign) {
    final theme = Theme.of(context);
    Color statusColor = campaign.status.toLowerCase() == 'active'
        ? Colors.green
        : (campaign.status.toLowerCase() == 'paused'
              ? Colors.orange
              : Colors.grey);

    return Card(
      color: theme.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    campaign.name,
                    style: TextStyle(
                      color: theme.textTheme.bodyLarge?.color,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    campaign.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: theme.dividerColor),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOverviewItem(
                  context,
                  "Total Spend",
                  "${campaign.currency} ${campaign.spend.toStringAsFixed(0)}",
                ),
                _buildOverviewItem(
                  context,
                  "Total Budget",
                  "${campaign.currency} ${campaign.budget.toStringAsFixed(0)}",
                ),
                _buildOverviewItem(
                  context,
                  "Daily Budget",
                  campaign.dailyBudget != null ? "${campaign.currency} ${campaign.dailyBudget!.toStringAsFixed(0)}" : "N/A",
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOverviewItem(
                  context,
                  "CPC",
                  campaign.costPerClick != null
                      ? "${campaign.currency} ${campaign.costPerClick!.toStringAsFixed(2)}"
                      : "N/A",
                ),
                _buildOverviewItem(
                  context,
                  "CPA",
                  campaign.costPerConversion != null
                      ? "${campaign.currency} ${campaign.costPerConversion!.toStringAsFixed(2)}"
                      : "N/A",
                ),
                _buildOverviewItem(
                  context,
                  "Conversions",
                  campaign.conversions?.toString() ?? "N/A",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewItem(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: theme.textTheme.bodyLarge?.color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard(
    BuildContext context,
    List<DailyMetric> history,
    List<ForecastPoint> forecast,
  ) {
    final theme = Theme.of(context);
    final List<FlSpot> historySpots = [];
    final List<FlSpot> forecastSpots = [];
    final List<FlSpot> lowerSpots = [];
    final List<FlSpot> upperSpots = [];

    for (int i = 0; i < history.length; i++) {
      historySpots.add(FlSpot(i.toDouble(), history[i].ctr));
    }

    if (history.isNotEmpty) {
      forecastSpots.add(
        FlSpot((history.length - 1).toDouble(), history.last.ctr),
      );
      lowerSpots.add(FlSpot((history.length - 1).toDouble(), history.last.ctr));
      upperSpots.add(FlSpot((history.length - 1).toDouble(), history.last.ctr));
    }

    for (int i = 0; i < forecast.length; i++) {
      final idx = (history.length + i).toDouble();
      forecastSpots.add(FlSpot(idx, forecast[i].predictedCtr));
      lowerSpots.add(FlSpot(idx, forecast[i].lowerBound));
      upperSpots.add(FlSpot(idx, forecast[i].upperBound));
    }

    String getDateString(double value) {
      final index = value.toInt();
      if (index >= 0 && index < history.length) {
        if (index % 7 == 0 || index == history.length - 1) {
          final parts = history[index].date.split('-');
          if (parts.length >= 3) {
            return "${parts[1]}/${parts[2]}";
          }
        }
      } else if (index >= history.length &&
          index < history.length + forecast.length) {
        final fIndex = index - history.length;
        if (fIndex == forecast.length - 1 || fIndex == 0) {
          final parts = forecast[fIndex].date.split('-');
          if (parts.length >= 3) {
            return "${parts[1]}/${parts[2]}";
          }
        }
      }
      return '';
    }

    return Card(
      color: theme.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "CTR Forecast (Next 7 Days)",
              style: TextStyle(
                color: theme.textTheme.titleLarge?.color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildLegendItem(context, "History", AppColors.primary, false),
                const SizedBox(width: 16),
                _buildLegendItem(context, "Forecast", Colors.amber, true),
                const SizedBox(width: 16),
                _buildLegendItem(
                  context,
                  "Confidence Bounds",
                  Colors.amber.withOpacity(0.3),
                  true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: theme.dividerColor, strokeWidth: 0.5),
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 45,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            "${(value * 100).toStringAsFixed(1)}%",
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withOpacity(0.7),
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              getDateString(value),
                              style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withOpacity(0.7),
                                fontSize: 9,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: historySpots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: forecastSpots,
                      isCurved: true,
                      color: Colors.amber,
                      barWidth: 3,
                      dashArray: [5, 5],
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: upperSpots,
                      isCurved: true,
                      color: Colors.amber.withOpacity(0.3),
                      barWidth: 1,
                      dashArray: [3, 3],
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: lowerSpots,
                      isCurved: true,
                      color: Colors.amber.withOpacity(0.3),
                      barWidth: 1,
                      dashArray: [3, 3],
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    String label,
    Color color,
    bool isDashed,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: isDashed ? null : color,
            borderRadius: BorderRadius.circular(1.5),
          ),
          child: isDashed
              ? Row(
                  children: List.generate(
                    3,
                    (index) => Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        color: color,
                      ),
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    Recommendation recommendation,
    String currency,
  ) {
    final theme = Theme.of(context);
    final isPositive = recommendation.changePercent >= 0;
    final color = isPositive ? Colors.green : Colors.orange;
    final icon = isPositive ? Icons.trending_up : Icons.trending_down;

    return Card(
      color: theme.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Recommendation (Trend: ${recommendation.trend.toUpperCase()})",
                    style: TextStyle(
                      color: theme.textTheme.bodyLarge?.color,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    recommendation.message,
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium?.color,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Suggested Daily Budget:",
                        style: TextStyle(
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(
                            0.7,
                          ),
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        "$currency ${recommendation.suggestedDailyBudget.toStringAsFixed(0)}",
                        style: TextStyle(
                          color: color,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
