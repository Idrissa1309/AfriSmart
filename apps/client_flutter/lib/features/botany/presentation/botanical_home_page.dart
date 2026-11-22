import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../data/botany_dto.dart';
import '../providers/botany_providers.dart';

const _categoryCodes = [
  'alimentaire',
  'medicinale',
  'aromatique',
  'condimentaire',
  'ornementale',
  'autre',
];

String plantCategoryLabel(AppLocalizations l10n, String code) => switch (code) {
      'alimentaire' => l10n.botCatAlimentaire,
      'medicinale' => l10n.botCatMedicinale,
      'aromatique' => l10n.botCatAromatique,
      'condimentaire' => l10n.botCatCondimentaire,
      'ornementale' => l10n.botCatOrnementale,
      'autre' => l10n.botCatAutre,
      _ => code,
    };

String benefitLevelLabel(AppLocalizations l10n, String code) => switch (code) {
      'alimentaire' => l10n.botLevelAlimentaire,
      'traditionnelle' => l10n.botLevelTraditionnelle,
      'etudes_scientifiques' => l10n.botLevelEtudes,
      'preuve_clinique' => l10n.botLevelClinique,
      _ => code,
    };

final botanicalFilterProvider = StateProvider<PlantFilter>(
  (ref) => (category: '', region: '', query: ''),
);

class BotanyHomePage extends ConsumerWidget {
  const BotanyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(botanicalFilterProvider);
    final plantsAsync = ref.watch(botanicalPlantsProvider(filter));
    final regionsAsync = ref.watch(plantRegionsProvider(null));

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
                      color: AfColors.accentBotanySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.eco_outlined,
                      color: AfColors.accentBotany,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.navBotanique,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.botSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AfTextField(
                label: l10n.botSearchHint,
                prefixIcon: Icons.search,
                onChanged: (value) => ref.read(botanicalFilterProvider.notifier).state =
                    (
                  category: filter.category,
                  region: filter.region,
                  query: value.trim(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _FilterChip(
                    label: l10n.botAllCategories,
                    selected: filter.category.isEmpty,
                    onTap: () => ref.read(botanicalFilterProvider.notifier).state =
                        (category: '', region: filter.region, query: filter.query),
                  ),
                  const SizedBox(width: 8),
                  for (final code in _categoryCodes) ...[
                    _FilterChip(
                      label: plantCategoryLabel(l10n, code),
                      selected: filter.category == code,
                      onTap: () => ref.read(botanicalFilterProvider.notifier).state =
                          (category: code, region: filter.region, query: filter.query),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            regionsAsync.maybeWhen(
              data: (regions) => regions.isEmpty
                  ? const SizedBox.shrink()
                  : SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          _FilterChip(
                            label: l10n.botAllRegions,
                            selected: filter.region.isEmpty,
                            onTap: () => ref.read(botanicalFilterProvider.notifier).state =
                                (category: filter.category, region: '', query: filter.query),
                          ),
                          const SizedBox(width: 8),
                          for (final region in regions) ...[
                            _FilterChip(
                              label: region,
                              selected: filter.region == region,
                              onTap: () => ref.read(botanicalFilterProvider.notifier).state =
                                  (
                                category: filter.category,
                                region: region,
                                query: filter.query,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: plantsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AfColors.accentBotany),
                ),
                error: (error, stackTrace) => Center(
                  child: AfEmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: l10n.errorNetwork,
                    action: AfButton(
                      label: l10n.botRetry,
                      expanded: false,
                      onPressed: () =>
                          ref.invalidate(botanicalPlantsProvider(filter)),
                    ),
                  ),
                ),
                data: (plants) {
                  if (plants.isEmpty) {
                    return AfEmptyState(
                      icon: Icons.eco_outlined,
                      message: l10n.botEmpty,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    itemCount: plants.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _PlantCard(plant: plants[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? Colors.white : AfColors.textSecondary,
      ),
      selectedColor: AfColors.accentBotany,
      checkmarkColor: Colors.white,
      backgroundColor: AfColors.surface,
      side: const BorderSide(color: AfColors.border),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}

class _PlantCard extends StatelessWidget {
  final BotanicalPlant plant;

  const _PlantCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localNames = <String>[
      if ((plant.nameWolof ?? '').isNotEmpty) plant.nameWolof!,
      if ((plant.namePulaar ?? '').isNotEmpty) plant.namePulaar!,
    ];

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(AfRadii.card),
      child: InkWell(
        onTap: () => context.push('/app/botanique/plante/${plant.slug}'),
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
                  color: AfColors.accentBotanySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.eco_outlined,
                  color: AfColors.accentBotany,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.scientificName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AfColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((plant.commonName ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        plant.commonName!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AfColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (localNames.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        localNames.join(' · '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AfColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AfColors.accentBotanySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  plantCategoryLabel(l10n, plant.category),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AfColors.accentBotany,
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
