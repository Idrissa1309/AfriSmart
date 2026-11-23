import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../data/agri_dto.dart';
import '../providers/agri_providers.dart';
import 'agri_sheets.dart';

const _farmPhotos = ['assets/images/farm_1.jpg', 'assets/images/farm_2.jpg'];

enum _AgriTab { exploitations, campagnes, activites, finances }

class AgricultureHomePage extends ConsumerStatefulWidget {
  const AgricultureHomePage({super.key});

  @override
  ConsumerState<AgricultureHomePage> createState() =>
      _AgricultureHomePageState();
}

class _AgricultureHomePageState extends ConsumerState<AgricultureHomePage> {
  _AgriTab _tab = _AgriTab.exploitations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final aggregatesAsync = ref.watch(agriAggregatesProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 800;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.agriTitle,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.agriSubtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isDesktop)
                    _GreenAddButton(
                      label: l10n.agriNewFarm,
                      onTap: () => showCreateFarmSheet(context, ref),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _AgriTabBar(
              active: _tab,
              onSelect: (value) => setState(() => _tab = value),
            ),
            Expanded(
              child: aggregatesAsync.when(
                loading: () => const Center(
                  child:
                      CircularProgressIndicator(color: AfColors.brandPrimary),
                ),
                error: (error, stackTrace) => Center(
                  child: AfEmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: l10n.errorNetwork,
                    action: AfButton(
                      label: l10n.healthRetry,
                      expanded: false,
                      onPressed: () =>
                          ref.invalidate(agriAggregatesProvider),
                    ),
                  ),
                ),
                data: (aggregates) => switch (_tab) {
                  _AgriTab.exploitations =>
                    _ExploitationsTab(aggregates: aggregates),
                  _AgriTab.campagnes => _CampaignsTab(aggregates: aggregates),
                  _AgriTab.activites => _ActivitiesTab(aggregates: aggregates),
                  _AgriTab.finances => _FinancesTab(aggregates: aggregates),
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: !isDesktop ? _mobileFab(context, _tab) : null,
    );
  }

  Widget? _mobileFab(BuildContext context, _AgriTab tab) {
    final l10n = AppLocalizations.of(context)!;
    return switch (tab) {
      _AgriTab.exploitations => FloatingActionButton.extended(
          backgroundColor: AfColors.brandPrimary,
          foregroundColor: Colors.white,
          onPressed: () => showCreateFarmSheet(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l10n.agriNewFarm),
        ),
      _AgriTab.campagnes => FloatingActionButton.extended(
          backgroundColor: AfColors.brandPrimary,
          foregroundColor: Colors.white,
          onPressed: () => _pickFarmAndCreateCampaign(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l10n.agriNewCampaign),
        ),
      _ => null,
    };
  }
}

Future<void> _pickFarmAndCreateCampaign(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context)!;
  final AgriAggregates aggregates;
  try {
    aggregates = await ref.read(agriAggregatesProvider.future);
  } catch (_) {
    return;
  }
  final farms = aggregates.farms;
  if (!context.mounted) return;
  if (farms.isEmpty) {
    showAgriError(context, l10n.agriFarmsEmpty);
    return;
  }
  final farmId = await showDialog<String>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(l10n.agriChooseFarm),
      children: [
        for (final farm in farms)
          SimpleDialogOption(
            onPressed: () => Navigator.of(dialogContext).pop(farm.id),
            child: Text(farm.name),
          ),
      ],
    ),
  );
  if (farmId != null && context.mounted) {
    await showCampaignSheet(context, ref, farmId);
  }
}

class _GreenAddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GreenAddButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AfColors.brandPrimaryDeep,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgriTabBar extends StatelessWidget {
  final _AgriTab active;
  final ValueChanged<_AgriTab> onSelect;

  const _AgriTabBar({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = {
      _AgriTab.exploitations: l10n.agriTabFarms,
      _AgriTab.campagnes: l10n.agriCampaigns,
      _AgriTab.activites: l10n.agriActivities,
      _AgriTab.finances: l10n.agriTabFinances,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              for (final entry in tabs.entries)
                _AgriTabItem(
                  label: entry.value,
                  active: entry.key == active,
                  onTap: () => onSelect(entry.key),
                ),
            ],
          ),
        ),
        Container(height: 1, color: const Color(0x14000000)),
      ],
    );
  }
}

class _AgriTabItem extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AgriTabItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFDCF2E1) : Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          border: Border(
            bottom: BorderSide(
              color: active ? AfColors.brandPrimary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? AfColors.textPrimary : AfColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final Widget? action;

  const _SectionHeading({required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

class _ExploitationsTab extends ConsumerWidget {
  final AgriAggregates aggregates;

  const _ExploitationsTab({required this.aggregates});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;

    if (aggregates.farms.isEmpty) {
      return Center(
        child: AfEmptyState(
          icon: Icons.agriculture_outlined,
          message: l10n.agriFarmsEmpty,
          action: AfButton(
            label: l10n.agriNewFarm,
            expanded: false,
            onPressed: () => showCreateFarmSheet(context, ref),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      children: [
        _SectionHeading(
          title: l10n.kpiFarms,
          action: width >= 800
              ? _GreenAddButton(
                  label: l10n.agriNewFarm,
                  onTap: () => showCreateFarmSheet(context, ref),
                )
              : null,
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: aggregates.farms.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: width >= 900 ? 2 : 1,
            mainAxisExtent: 150,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) => _FarmCard(
            farm: aggregates.farms[index],
            photo: _farmPhotos[index % _farmPhotos.length],
          ),
        ),
        const SizedBox(height: 24),
        if (width >= 800)
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: _YieldCard(aggregates: aggregates)),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: _ResultCard(aggregates: aggregates)),
            ],
          )
        else ...[
          _YieldCard(aggregates: aggregates),
          const SizedBox(height: 16),
          _ResultCard(aggregates: aggregates),
        ],
      ],
    );
  }
}

class _FarmCard extends StatelessWidget {
  final Farm farm;
  final String photo;

  const _FarmCard({required this.farm, required this.photo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/app/agriculture/farm/${farm.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  photo,
                  width: 148,
                  height: 126,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      farm.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((farm.region ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.agriRegionShort(farm.region!),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AfColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      formatHa(farm.totalAreaHa,
                          unavailable: l10n.agriSummaryUnavailable),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AfColors.brandPrimarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.place_outlined,
                  color: AfColors.brandPrimary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YieldCard extends StatelessWidget {
  final AgriAggregates aggregates;

  const _YieldCard({required this.aggregates});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kgByYear = <int, double>{};
    for (final harvest in aggregates.harvests) {
      final double? kg = switch (harvest.unit) {
        'kg' => harvest.quantity,
        'tonne' => harvest.quantity * 1000,
        _ => null,
      };
      if (kg != null) {
        kgByYear[harvest.date.year] = (kgByYear[harvest.date.year] ?? 0) + kg;
      }
    }
    final years = kgByYear.keys.toList()..sort();
    final chartYears =
        years.length > 3 ? years.sublist(years.length - 3) : years;

    double? avgYieldTHa;
    var areaTotal = 0.0;
    var weighted = 0.0;
    for (final summary in aggregates.summaries.values) {
      final yieldHa = summary.yieldKgPerHa;
      final area = summary.cultivatedAreaHa;
      if (yieldHa != null && area != null && area > 0) {
        weighted += yieldHa * area;
        areaTotal += area;
      }
    }
    if (areaTotal > 0) avgYieldTHa = weighted / areaTotal / 1000;

    int? deltaPct;
    if (chartYears.length >= 2) {
      final previous = kgByYear[chartYears[chartYears.length - 2]] ?? 0;
      final current = kgByYear[chartYears.last] ?? 0;
      if (previous > 0) {
        deltaPct = ((current - previous) / previous * 100).round();
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.agriYieldTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (avgYieldTHa != null)
                    Text(
                      '${avgYieldTHa.toStringAsFixed(1)} t/ha',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AfColors.brandPrimary,
                      ),
                    ),
                  if (deltaPct != null && deltaPct > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.agriYieldDelta(deltaPct),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AfColors.brandPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            child: chartYears.isEmpty
                ? Text(
                    l10n.agriYieldUnavailable,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AfColors.textSecondary,
                    ),
                  )
                : _YieldChart(
                    kgByYear: {
                      for (final year in chartYears) year: kgByYear[year]!,
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _YieldChart extends StatelessWidget {
  final Map<int, double> kgByYear;

  const _YieldChart({required this.kgByYear});

  @override
  Widget build(BuildContext context) {
    final years = kgByYear.keys.toList();
    final maxKg = kgByYear.values.fold(0.0, maxOf);
    final maxT = maxKg / 1000;
    final midT = maxT / 2;
    final maxLabel = formatNumber(double.parse(maxT.toStringAsFixed(1)));
    final midLabel = formatNumber(double.parse(midT.toStringAsFixed(1)));

    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 36,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      maxLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    Text(
                      midLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const Text(
                      '0',
                      style: TextStyle(
                        fontSize: 11,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Stack(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(height: 1, color: const Color(0x14000000)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final year in years)
                          Expanded(
                            child: Center(
                              child: Container(
                                width: 34,
                                height: maxKg <= 0
                                    ? 6
                                    : 30 + (kgByYear[year]! / maxKg) * 130,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [Color(0xFF166534), Color(0xFF4ADE80)],
                                  ),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(8),
                                  ),
                                ),
                              ),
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
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 46),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final year in years)
                    Expanded(
                      child: Center(
                        child: Text(
                          '$year',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static double maxOf(double a, double b) => a > b ? a : b;
}

class _ResultCard extends StatelessWidget {
  final AgriAggregates aggregates;

  const _ResultCard({required this.aggregates});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    var expenses = 0.0;
    var gross = 0.0;
    for (final summary in aggregates.summaries.values) {
      expenses += summary.totalExpenses;
      expenses += summary.totalExpenses;
      gross += summary.grossResult;
    }
    final compactDelta = gross >= 1000
        ? '${(gross / 1000).round()}k'
        : formatNumber(gross);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.agriResultTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const Spacer(),
          Text(
            formatXOF(gross),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (gross > 0)
            Row(
              children: [
                Text(
                  l10n.agriFinanceDelta(compactDelta),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCF2E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            )
          else
            Text(
              '${l10n.agriSummaryExpenses} ${formatXOF(expenses)}',
              style: const TextStyle(
                fontSize: 14,
                color: AfColors.textSecondary,
              ),
            ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Image.asset(
              'assets/images/agri_coins.png',
              width: 92,
              height: 92,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _CampaignsTab extends ConsumerWidget {
  final AgriAggregates aggregates;

  const _CampaignsTab({required this.aggregates});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;

    final cards = <Widget>[];
    for (final farm in aggregates.farms) {
      final campaigns = aggregates.campaignsByFarm[farm.id] ?? const [];
      for (final campaign in campaigns) {
        cards.add(_CampaignCard(campaign: campaign, farmName: farm.name));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      children: [
        _SectionHeading(
          title: l10n.agriCampaigns,
          action: width >= 800 && aggregates.farms.isNotEmpty
              ? _GreenAddButton(
                  label: l10n.agriNewCampaign,
                  onTap: () => _pickFarmAndCreateCampaign(context, ref),
                )
              : null,
        ),
        const SizedBox(height: 14),
        if (aggregates.farms.isEmpty)
          AfEmptyState(
            icon: Icons.agriculture_outlined,
            message: l10n.agriFarmsEmpty,
            action: AfButton(
              label: l10n.agriNewFarm,
              expanded: false,
              onPressed: () => showCreateFarmSheet(context, ref),
            ),
          )
        else if (cards.isEmpty)
          AfEmptyState(
            icon: Icons.calendar_today_outlined,
            message: l10n.agriNoCampaigns,
            action: AfButton(
              label: l10n.agriNewCampaign,
              expanded: false,
              onPressed: () => _pickFarmAndCreateCampaign(context, ref),
            ),
          )
        else ...[
          for (final card in cards) ...[card, const SizedBox(height: 12)],
        ],
      ],
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final Campaign campaign;
  final String farmName;

  const _CampaignCard({required this.campaign, required this.farmName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = campaign.status == 'active';
    final dates = [
      if (campaign.startDate != null) formatDate(campaign.startDate!),
      if (campaign.endDate != null) formatDate(campaign.endDate!),
    ];

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/app/agriculture/farm/${campaign.farmId}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AfColors.brandPrimarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.grass_outlined,
                  color: AfColors.brandPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AfColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        farmName,
                        if ((campaign.season ?? '').isNotEmpty)
                          campaign.season!,
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AfColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (dates.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        dates.join(' → '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AfColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFDCF2E1)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  active ? l10n.agriCampaignActive : l10n.agriCampaignClosed,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? const Color(0xFF166534)
                        : AfColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivitiesTab extends ConsumerWidget {
  final AgriAggregates aggregates;

  const _ActivitiesTab({required this.aggregates});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final entries = <(DateTime, IconData, String, String)>[];
    for (final activity in aggregates.activities) {
      entries.add((
        activity.date,
        _activityIcon(activity.type),
        activityLabel(l10n, activity.type),
        activity.description ?? '',
      ));
    }
    for (final harvest in aggregates.harvests) {
      entries.add((
        harvest.date,
        Icons.agriculture_outlined,
        l10n.typeRecolte,
        '${formatNumber(harvest.quantity)} ${_unitShort(harvest.unit)} · '
            '${destinationLabel(l10n, harvest.destination)}',
      ));
    }
    entries.sort((a, b) => b.$1.compareTo(a.$1));
    final visible = entries.take(60).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      children: [
        _SectionHeading(title: l10n.agriActivities),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          AfEmptyState(
            icon: Icons.task_alt_outlined,
            message: l10n.agriNoActivities,
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AfColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                for (final (index, entry) in visible.indexed) ...[
                  if (index > 0)
                    Container(height: 1, color: const Color(0x0F000000)),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 19,
                      backgroundColor: AfColors.brandPrimarySoft,
                      child: Icon(entry.$2,
                          size: 20, color: AfColors.brandPrimary),
                    ),
                    title: Text(
                      entry.$3,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AfColors.textPrimary,
                      ),
                    ),
                    subtitle: entry.$4.isEmpty
                        ? null
                        : Text(
                            entry.$4,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AfColors.textSecondary,
                            ),
                          ),
                    trailing: Text(
                      formatDate(entry.$1),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  IconData _activityIcon(String type) => switch (type) {
        'semis' => Icons.grass_outlined,
        'irrigation' => Icons.water_drop_outlined,
        'fertilisation' => Icons.spa_outlined,
        'traitement' => Icons.science_outlined,
        'desherbage' => Icons.cleaning_services_outlined,
        'recolte' => Icons.agriculture_outlined,
        _ => Icons.task_alt_outlined,
      };

  String _unitShort(String unit) => switch (unit) {
        'kg' => 'kg',
        'tonne' => 't',
        'sac' => 'sac',
        'piece' => 'pc',
        _ => unit,
      };
}

class _FinancesTab extends StatelessWidget {
  final AgriAggregates aggregates;

  const _FinancesTab({required this.aggregates});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final expenses = [...aggregates.expenses]
      ..sort((a, b) => b.date.compareTo(a.date));
    final revenues = [...aggregates.revenues]
      ..sort((a, b) => b.date.compareTo(a.date));
    var totalRevenues = 0.0;
    var totalExpenses = 0.0;
    var gross = 0.0;
    for (final summary in aggregates.summaries.values) {
      totalRevenues += summary.totalRevenues;
      totalExpenses += summary.totalExpenses;
      gross += summary.grossResult;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      children: [
        _SectionHeading(title: l10n.agriTabFinances),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AfColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            children: [
              _FinanceRow(
                label: l10n.agriSummaryRevenues,
                amount: formatXOF(totalRevenues),
                color: const Color(0xFF16A34A),
              ),
              const SizedBox(height: 10),
              _FinanceRow(
                label: l10n.agriSummaryExpenses,
                amount: formatXOF(totalExpenses),
                color: const Color(0xFFDC2626),
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: const Color(0x14000000)),
              const SizedBox(height: 10),
              _FinanceRow(
                label: l10n.agriSummaryGrossResult,
                amount: formatXOF(gross),
                color: AfColors.textPrimary,
                bold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.agriExpenses,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AfColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (expenses.isEmpty)
          Text(
            l10n.agriNoExpenses,
            style: const TextStyle(
              fontSize: 14,
              color: AfColors.textSecondary,
            ),
          )
        else
          ...[
            for (final expense in expenses.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        categoryLabel(l10n, expense.category),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AfColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatDate(expense.date),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '-${formatXOF(expense.amount)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        const SizedBox(height: 20),
        Text(
          l10n.agriRevenues,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AfColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (revenues.isEmpty)
          Text(
            l10n.agriNoRevenues,
            style: const TextStyle(
              fontSize: 14,
              color: AfColors.textSecondary,
            ),
          )
        else
          ...[
            for (final revenue in revenues.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        (revenue.source ?? revenue.description ?? l10n.agriRevenues),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AfColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatDate(revenue.date),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '+${formatXOF(revenue.amount)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
          ],
      ],
    );
  }
}

class _FinanceRow extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final bool bold;

  const _FinanceRow({
    required this.label,
    required this.amount,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: AfColors.textPrimary,
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
