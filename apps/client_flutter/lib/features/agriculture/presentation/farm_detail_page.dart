import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../data/agri_dto.dart';
import '../providers/agri_providers.dart';
import 'agri_sheets.dart';

class FarmDetailPage extends ConsumerWidget {
  final String farmId;

  const FarmDetailPage({super.key, required this.farmId});

  Future<void> _deleteFarm(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AfConfirmDialog.show(
      context,
      title: l10n.agriDeleteFarm,
      body: l10n.agriDeleteFarmConfirm,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(farmsProvider.notifier).deleteFarm(farmId);
      if (context.mounted) context.pop();
    } catch (error) {
      if (context.mounted) showAgriError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detailAsync = ref.watch(farmDetailProvider(farmId));

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(
        title: detailAsync.value?.farm.name != null
            ? Text(detailAsync.value!.farm.name, overflow: TextOverflow.ellipsis)
            : const Text(''),
        actions: [
          IconButton(
            tooltip: l10n.agriDeleteFarm,
            icon: const Icon(Icons.delete_outline, color: AfColors.error),
            onPressed: () => _deleteFarm(context, ref),
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AfColors.brandPrimary)),
        error: (error, stackTrace) => Center(
          child: AfEmptyState(
            icon: Icons.cloud_off_outlined,
            message: error is Exception ? l10n.errorNetwork : l10n.errorGeneric,
            action: AfButton(
              label: l10n.confirm,
              expanded: false,
              onPressed: () => ref.invalidate(farmDetailProvider(farmId)),
            ),
          ),
        ),
        data: (detail) => _FarmDetailBody(detail: detail),
      ),
    );
  }
}

class _FarmDetailBody extends ConsumerWidget {
  final FarmDetail detail;

  const _FarmDetailBody({required this.detail});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final farmId = detail.farm.id;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
      children: [
        _SummaryCard(detail: detail),
        const SizedBox(height: 24),
        _sectionHeader(
          title: l10n.agriCampaigns,
          actionLabel: l10n.agriNewCampaign,
          onAction: () => showCampaignSheet(context, ref, farmId),
        ),
        const SizedBox(height: 8),
        if (detail.campaigns.isEmpty)
          _EmptyLine(message: l10n.agriNoCampaigns)
        else ...[
          for (final campaign in detail.campaigns)
            _CampaignTile(detail: detail, campaign: campaign),
        ],
        const SizedBox(height: 24),
        _sectionHeader(
          title: l10n.agriParcels,
          actionLabel: l10n.agriNewParcel,
          onAction: () => showParcelSheet(context, ref, farmId),
        ),
        const SizedBox(height: 8),
        if (detail.parcels.isEmpty)
          _EmptyLine(message: l10n.agriNoParcels)
        else
          AfCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final parcel in detail.parcels)
                  ListTile(
                    leading: const Icon(Icons.map_outlined, color: AfColors.brandPrimary),
                    title: Text(parcel.name),
                    subtitle: parcel.soilType != null ? Text(parcel.soilType!) : null,
                    trailing: Text(
                      formatHa(parcel.areaHa, unavailable: l10n.agriSummaryUnavailable),
                      style: const TextStyle(fontSize: 13, color: AfColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        _sectionHeader(
          title: l10n.agriExpenses,
          actionLabel: l10n.agriNewExpense,
          onAction: () => showExpenseSheet(
            context,
            ref,
            farmId: farmId,
            campaigns: [
              for (final campaign in detail.campaigns)
                (id: campaign.id, name: campaign.name),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (detail.expenses.isEmpty)
          _EmptyLine(message: l10n.agriNoExpenses)
        else
          AfCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final expense in detail.expenses)
                  ListTile(
                    leading: const Icon(Icons.payments_outlined, color: AfColors.error),
                    title: Text(categoryLabel(l10n, expense.category)),
                    subtitle: Text(formatDate(expense.date)),
                    trailing: Text(
                      '-${formatXOF(expense.amount)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AfColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        _sectionHeader(
          title: l10n.agriRevenues,
          actionLabel: l10n.agriNewRevenue,
          onAction: () => showRevenueSheet(
            context,
            ref,
            farmId: farmId,
            campaigns: [
              for (final campaign in detail.campaigns)
                (id: campaign.id, name: campaign.name),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (detail.revenues.isEmpty)
          _EmptyLine(message: l10n.agriNoRevenues)
        else
          AfCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final revenue in detail.revenues)
                  ListTile(
                    leading: const Icon(Icons.savings_outlined, color: AfColors.brandPrimary),
                    title: Text(revenue.source ?? l10n.agriSummaryRevenues),
                    subtitle: Text(formatDate(revenue.date)),
                    trailing: Text(
                      '+${formatXOF(revenue.amount)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AfColors.brandPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sectionHeader({
    required String title,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final FarmDetail detail;

  const _SummaryCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = detail.summary;
    final unavailable = l10n.agriSummaryUnavailable;

    final tiles = <(String, String, Color)>[
      (l10n.agriSummaryExpenses, formatXOF(summary.totalExpenses), AfColors.textPrimary),
      (l10n.agriSummaryRevenues, formatXOF(summary.totalRevenues), AfColors.textPrimary),
      (
        l10n.agriSummaryGrossResult,
        formatXOF(summary.grossResult),
        summary.grossResult >= 0 ? AfColors.brandPrimary : AfColors.error
      ),
      (l10n.agriSummaryCostPerHa, summary.costPerHa == null ? unavailable : formatXOF(summary.costPerHa!), AfColors.textPrimary),
      (
        l10n.agriSummaryCultivatedArea,
        summary.cultivatedAreaHa == null ? unavailable : formatNumber(summary.cultivatedAreaHa!),
        AfColors.textPrimary
      ),
      (l10n.agriSummaryHarvestKg, formatNumber(summary.harvestKg), AfColors.textPrimary),
      (
        l10n.agriSummaryYield,
        summary.yieldKgPerHa == null ? unavailable : formatNumber(summary.yieldKgPerHa!),
        AfColors.textPrimary
      ),
    ];

    return AfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((detail.farm.locality ?? '').isNotEmpty ||
              (detail.farm.region ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                [
                  if ((detail.farm.locality ?? '').isNotEmpty) detail.farm.locality!,
                  if ((detail.farm.region ?? '').isNotEmpty) detail.farm.region!,
                ].join(' · '),
                style: const TextStyle(fontSize: 13, color: AfColors.textSecondary),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 480 ? 3 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: crossAxisCount == 3 ? 2.2 : 1.5,
                children: [
                  for (final (label, value, color) in tiles)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AfColors.page,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AfColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Flexible(
                            child: Text(
                              value,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CampaignTile extends ConsumerWidget {
  final FarmDetail detail;
  final CampaignDetail campaign;

  const _CampaignTile({required this.detail, required this.campaign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dates = [
      if (campaign.startDate != null) formatDate(campaign.startDate!),
      if (campaign.season != null) campaign.season!,
    ];

    return AfCard(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  campaign.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: campaign.status == 'active'
                      ? AfColors.brandPrimarySoft
                      : AfColors.accentHealthSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  campaign.status == 'active'
                      ? l10n.agriCampaignActive
                      : l10n.agriCampaignClosed,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: campaign.status == 'active'
                        ? AfColors.brandPrimary
                        : AfColors.accentHealth,
                  ),
                ),
              ),
            ],
          ),
          subtitle: dates.isEmpty ? null : Text(dates.join(' · '), style: const TextStyle(fontSize: 12)),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 8),
            _PlantingsSection(detail: detail, campaign: campaign),
          ],
        ),
      ),
    );
  }
}

class _PlantingsSection extends ConsumerWidget {
  final FarmDetail detail;
  final CampaignDetail campaign;

  const _PlantingsSection({required this.detail, required this.campaign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final farmId = detail.farm.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (campaign.plantings.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.agriNoCrops,
              style: const TextStyle(fontSize: 13, color: AfColors.textSecondary),
            ),
          ),
        for (final planting in campaign.plantings)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              collapsedBackgroundColor: AfColors.page,
              backgroundColor: AfColors.page,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text(
                planting.cropName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AfColors.textPrimary,
                ),
              ),
              subtitle: Text(
                [
                  if (planting.variety != null) planting.variety!,
                  if (planting.areaHa != null) formatNumber(planting.areaHa!),
                ].join(' · '),
                style: const TextStyle(fontSize: 12),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.agriActivities,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AfColors.textPrimary,
                    ),
                  ),
                ),
                for (final activity in planting.activities)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.task_alt_outlined, size: 18),
                    title: Text(activityLabel(l10n, activity.type)),
                    subtitle: activity.description != null ? Text(activity.description!) : null,
                    trailing: Text(
                      formatDate(activity.date),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => showActivitySheet(
                      context,
                      ref,
                      farmId: farmId,
                      plantingId: planting.id,
                    ),
                    child: Text('+ ${l10n.agriNewActivity}'),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.agriHarvests,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AfColors.textPrimary,
                    ),
                  ),
                ),
                if (planting.harvests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.agriNoCrops,
                      style: const TextStyle(fontSize: 12, color: AfColors.textSecondary),
                    ),
                  ),
                for (final harvest in planting.harvests)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.agriculture_outlined, size: 18),
                    title: Text('${formatNumber(harvest.quantity)} ${harvest.unit}'),
                    subtitle: Text(destinationLabel(l10n, harvest.destination)),
                    trailing: Text(
                      formatDate(harvest.date),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => showHarvestSheet(
                      context,
                      ref,
                      farmId: farmId,
                      plantingId: planting.id,
                    ),
                    child: Text('+ ${l10n.agriNewHarvest}'),
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => showPlantingSheet(
              context,
              ref,
              farmId: farmId,
              campaignId: campaign.id,
              parcels: [
                for (final parcel in detail.parcels) (id: parcel.id, name: parcel.name),
              ],
            ),
            child: Text('+ ${l10n.agriNewCrop}'),
          ),
        ),
        if (campaign.status == 'active')
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () async {
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .closeCampaign(campaign.id);
                } catch (error) {
                  if (context.mounted) showAgriError(context, error);
                }
              },
              child: Text(l10n.agriCloseCampaign),
            ),
          ),
      ],
    );
  }
}

class _EmptyLine extends StatelessWidget {
  final String message;

  const _EmptyLine({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: AfColors.textSecondary),
      ),
    );
  }
}
