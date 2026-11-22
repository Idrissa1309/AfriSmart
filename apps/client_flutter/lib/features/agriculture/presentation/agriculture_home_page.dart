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

class AgricultureHomePage extends ConsumerWidget {
  const AgricultureHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final farmsAsync = ref.watch(farmsProvider);

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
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
                      Icons.agriculture_outlined,
                      color: AfColors.brandPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.navAgriculture,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.irrTitle,
                    onPressed: () => context.push('/app/agriculture/irrigation'),
                    icon: const Icon(Icons.water_drop_outlined,
                        color: AfColors.brandPrimary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.agriSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: farmsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator(color: AfColors.brandPrimary)),
                error: (error, stackTrace) => Center(
                  child: AfEmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: l10n.errorNetwork,
                    action: AfButton(
                      label: l10n.confirm,
                      expanded: false,
                      onPressed: () => ref.invalidate(farmsProvider),
                    ),
                  ),
                ),
                data: (farms) {
                  if (farms.isEmpty) {
                    return AfEmptyState(
                      icon: Icons.agriculture_outlined,
                      message: l10n.agriFarmsEmpty,
                      action: AfButton(
                        label: l10n.agriNewFarm,
                        expanded: false,
                        onPressed: () => showCreateFarmSheet(context, ref),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                    itemCount: farms.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _FarmCard(farm: farms[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AfColors.brandPrimary,
        foregroundColor: Colors.white,
        onPressed: () => showCreateFarmSheet(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.agriNewFarm),
      ),
    );
  }
}

class _FarmCard extends StatelessWidget {
  final Farm farm;

  const _FarmCard({required this.farm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locationParts = [
      if ((farm.locality ?? '').isNotEmpty) farm.locality!,
      if ((farm.region ?? '').isNotEmpty) farm.region!,
    ];

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(AfRadii.card),
      child: InkWell(
        onTap: () => context.push('/app/agriculture/farm/${farm.id}'),
        borderRadius: BorderRadius.circular(AfRadii.card),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AfRadii.card),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AfColors.brandPrimarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.agriculture_outlined,
                  color: AfColors.brandPrimary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AfColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (locationParts.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        locationParts.join(' · '),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AfColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatHa(farm.totalAreaHa, unavailable: l10n.agriSummaryUnavailable),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AfColors.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AfColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
