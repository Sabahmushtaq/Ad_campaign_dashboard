import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../injection_container.dart';
import '../bloc/campaigns_bloc.dart';
import '../bloc/theme_cubit.dart';
import '../widgets/meta_test_events_sheet.dart';
import '../../../domain/dashboard/entities/campaign.dart';

class CampaignListPage extends StatelessWidget {
  const CampaignListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CampaignsBloc>()..add(const FetchCampaignsEvent()),
      child: const CampaignListView(),
    );
  }
}

class CampaignListView extends StatelessWidget {
  const CampaignListView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Campaigns',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Meta test events',
            icon: const Icon(Icons.science_outlined),
            onPressed: () => MetaTestEventsSheet.show(context),
          ),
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
      body: BlocBuilder<CampaignsBloc, CampaignsState>(
        builder: (context, state) {
          if (state is CampaignsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          } else if (state is CampaignsLoaded) {
            return Column(
              children: [
                _buildFilterBar(context, state.currentFilter),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<CampaignsBloc>().add(const FetchCampaignsEvent(isRefresh: true));
                    },
                    child: state.filteredCampaigns.isEmpty
                        ? _buildEmptyState(context)
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.filteredCampaigns.length,
                            itemBuilder: (context, index) {
                              final campaign = state.filteredCampaigns[index];
                              return _buildCampaignCard(context, campaign);
                            },
                          ),
                  ),
                ),
              ],
            );
          } else if (state is CampaignsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CampaignsBloc>().add(const FetchCampaignsEvent());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Retry', style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, String currentFilter) {
    final filters = ['All', 'Active', 'Paused'];
    final theme = Theme.of(context);
    return Container(
      color: theme.appBarTheme.backgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: filters.map((filter) {
          final isSelected = currentFilter.toLowerCase() == filter.toLowerCase();
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () {
                  context.read<CampaignsBloc>().add(FilterCampaignsEvent(filter));
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : theme.cardColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : theme.dividerColor,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCampaignCard(BuildContext context, Campaign campaign) {
    final spendRatio = campaign.budget > 0 ? (campaign.spend / campaign.budget) : 0.0;
    final double calculatedCtr = campaign.impressions > 0 
        ? (campaign.clicks / campaign.impressions) 
        : 0.0;
    final ctrText = "${(calculatedCtr * 100).toStringAsFixed(2)}%";
    final theme = Theme.of(context);

    Color statusColor;
    switch (campaign.status.toLowerCase()) {
      case 'active':
        statusColor = Colors.green;
        break;
      case 'paused':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      color: theme.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/detail',
            arguments: campaign.id,
          );
        },
        borderRadius: BorderRadius.circular(16),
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              const SizedBox(height: 8),
              Text(
                'Channel: ${campaign.channel}  •  Objective: ${campaign.objective}',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Spend: ${campaign.currency} ${campaign.spend.toStringAsFixed(0)}",
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    "Budget: ${campaign.currency} ${campaign.budget.toStringAsFixed(0)}",
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: spendRatio.clamp(0.0, 1.0),
                  backgroundColor: theme.brightness == Brightness.dark ? const Color(0xff334155) : const Color(0xffe2e8f0),
                  color: spendRatio >= 0.9 ? Colors.redAccent : AppColors.primary,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetricItem(context, "Impressions", _formatNumber(campaign.impressions)),
                  _buildMetricItem(context, "Clicks", _formatNumber(campaign.clicks)),
                  _buildMetricItem(context, "CTR (Calc)", ctrText),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: theme.textTheme.bodyLarge?.color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        'No campaigns found matching this filter.',
        style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 16),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return "${(number / 1000000).toStringAsFixed(1)}M";
    } else if (number >= 1000) {
      return "${(number / 1000).toStringAsFixed(1)}K";
    }
    return number.toString();
  }
}
