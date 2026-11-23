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

enum _BotanyTab { plantes, usages, precautions }

String? _plantPhoto(BotanicalPlant plant) {
  final haystack =
      '${plant.slug} ${plant.commonName ?? ''} ${plant.scientificName}'
          .toLowerCase();
  if (haystack.contains('neem') || haystack.contains('azadirachta')) {
    return 'assets/images/plant_neem.jpg';
  }
  if (haystack.contains('baobab') || haystack.contains('adansonia')) {
    return 'assets/images/plant_baobab.jpg';
  }
  if (haystack.contains('hibiscus') || haystack.contains('bissap')) {
    return 'assets/images/plant_hibiscus.jpg';
  }
  if (haystack.contains('moringa')) {
    return 'assets/images/plant_moringa.jpg';
  }
  if (haystack.contains('thym') || haystack.contains('thymus')) {
    return 'assets/images/plant_thym.jpg';
  }
  return null;
}

class BotanyHomePage extends ConsumerStatefulWidget {
  const BotanyHomePage({super.key});

  @override
  ConsumerState<BotanyHomePage> createState() => _BotanyHomePageState();
}

class _BotanyHomePageState extends ConsumerState<BotanyHomePage> {
  _BotanyTab _tab = _BotanyTab.plantes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => context.go('/app/dashboard'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n.navHome,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AfColors.textSecondary,
                  ),
                  Text(
                    l10n.botBreadcrumbModule,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AfColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Text(
                l10n.botTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AfColors.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Text(
                l10n.botSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _BotanyTabBar(
              active: _tab,
              onSelect: (value) => setState(() => _tab = value),
            ),
            Expanded(
              child: switch (_tab) {
                _BotanyTab.plantes => const _PlantesTab(),
                _BotanyTab.usages => const _UsagesTab(),
                _BotanyTab.precautions => const _PrecautionsTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BotanyTabBar extends StatelessWidget {
  final _BotanyTab active;
  final ValueChanged<_BotanyTab> onSelect;

  const _BotanyTabBar({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = {
      _BotanyTab.plantes: l10n.botTabPlants,
      _BotanyTab.usages: l10n.botTabUses,
      _BotanyTab.precautions: l10n.botPrecautions,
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
                GestureDetector(
                  onTap: () => onSelect(entry.key),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    foregroundDecoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: entry.key == active
                              ? AfColors.brandPrimary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            entry.key == active ? FontWeight.w700 : FontWeight.w600,
                        color: entry.key == active
                            ? AfColors.brandPrimary
                            : AfColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(height: 1, color: const Color(0x14000000)),
      ],
    );
  }
}

class _FilterRow extends ConsumerWidget {
  const _FilterRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(botanicalFilterProvider);
    final regionsAsync = ref.watch(plantRegionsProvider(null));

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Row(
        children: [
          Expanded(
            child: AfTextField(
              label: l10n.botSearchHint,
              prefixIcon: Icons.search,
              onChanged: (value) =>
                  ref.read(botanicalFilterProvider.notifier).state =
                      (
                category: filter.category,
                region: filter.region,
                query: value.trim(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _FilterDropdown(
            hint: filter.category.isEmpty
                ? l10n.botAllCategories
                : plantCategoryLabel(l10n, filter.category),
            items: [
              for (final code in _categoryCodes)
                (value: code, label: plantCategoryLabel(l10n, code)),
            ],
            selected: filter.category,
            onSelect: (value) =>
                ref.read(botanicalFilterProvider.notifier).state =
                    (
              category: value,
              region: filter.region,
              query: filter.query,
            ),
          ),
          const SizedBox(width: 12),
          regionsAsync.maybeWhen(
            data: (regions) => regions.isEmpty
                ? const SizedBox.shrink()
                : _FilterDropdown(
                    hint: filter.region.isEmpty
                        ? l10n.botAllRegions
                        : filter.region,
                    items: [
                      for (final region in regions)
                        (value: region, label: region),
                    ],
                    selected: filter.region,
                    onSelect: (value) =>
                        ref.read(botanicalFilterProvider.notifier).state =
                            (
                      category: filter.category,
                      region: value,
                      query: filter.query,
                    ),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String hint;
  final List<({String value, String label})> items;
  final String selected;
  final ValueChanged<String> onSelect;

  const _FilterDropdown({
    required this.hint,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AfColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected.isEmpty ? null : selected,
          hint: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hint,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AfColors.textPrimary,
                ),
              ),
            ],
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: AfColors.textSecondary,
          ),
          dropdownColor: AfColors.surface,
          borderRadius: BorderRadius.circular(12),
          items: [
            for (final item in items)
              DropdownMenuItem<String>(
                value: item.value,
                child: Text(item.label, style: const TextStyle(fontSize: 14)),
              ),
          ],
          onChanged: (value) {
            if (value != null) onSelect(value);
          },
        ),
      ),
    );
  }
}

class _PlantesTab extends ConsumerWidget {
  const _PlantesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(botanicalFilterProvider);
    final plantsAsync = ref.watch(botanicalPlantsProvider(filter));
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilterRow(),
          const SizedBox(height: 8),
          plantsAsync.when(
            loading: () => const SizedBox(
              height: 180,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentBotany),
              ),
            ),
            error: (error, stackTrace) => AfEmptyState(
              icon: Icons.cloud_off_outlined,
              message: l10n.errorNetwork,
              action: AfButton(
                label: l10n.botRetry,
                expanded: false,
                onPressed: () =>
                    ref.invalidate(botanicalPlantsProvider(filter)),
              ),
            ),
            data: (plants) {
              if (plants.isEmpty) {
                return AfEmptyState(
                  icon: Icons.eco_outlined,
                  message: l10n.botEmpty,
                );
              }
              final hasFilter = filter.category.isNotEmpty ||
                  filter.region.isNotEmpty ||
                  filter.query.isNotEmpty;
              final featured = plants.first;
              final others =
                  hasFilter ? <BotanicalPlant>[] : plants.skip(1).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FeaturedPlantCard(plant: featured),
                  if (others.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.botPopular,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: others.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: width >= 1100
                            ? 4
                            : width >= 800
                                ? 3
                                : width >= 520
                                    ? 2
                                    : 1,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) =>
                          _PlantGridCard(plant: others[index]),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PlantPhoto extends StatelessWidget {
  final BotanicalPlant plant;

  const _PlantPhoto({required this.plant});

  @override
  Widget build(BuildContext context) {
    final photo = _plantPhoto(plant);
    if (photo != null) {
      return Image.asset(photo, fit: BoxFit.cover);
    }
    return Container(
      color: AfColors.accentBotanySoft,
      child: const Icon(Icons.eco_outlined, color: AfColors.accentBotany),
    );
  }
}

class _FeaturedPlantCard extends StatelessWidget {
  final BotanicalPlant plant;

  const _FeaturedPlantCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localNames = <String>[
      if ((plant.nameWolof ?? '').isNotEmpty) plant.nameWolof!,
      if ((plant.namePulaar ?? '').isNotEmpty) plant.namePulaar!,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 280,
              height: 180,
              child: _PlantPhoto(plant: plant),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.commonName ?? plant.scientificName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
                if (localNames.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.botLocalName(localNames.join(', ')),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AfColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (plant.traditionalUsages.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.botUsagesLabel(
                      plant.traditionalUsages.take(3).join(', '),
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AfColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
                const SizedBox(height: 8),
                for (final benefit
                    in plant.benefits.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: AfColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            benefit.label,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: AfColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: Material(
                    color: AfColors.brandPrimaryDeep,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => context
                          .push('/app/botanique/plante/${plant.slug}'),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.botViewMore,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward,
                                size: 16, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantGridCard extends StatelessWidget {
  final BotanicalPlant plant;

  const _PlantGridCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push('/app/botanique/plante/${plant.slug}'),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 18, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: _PlantPhoto(plant: plant),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.commonName ?? plant.scientificName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AfColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          l10n.botViewMore,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AfColors.brandPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: AfColors.brandPrimary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UsagesTab extends ConsumerWidget {
  const _UsagesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final plantsAsync =
        ref.watch(botanicalPlantsProvider((category: '', region: '', query: '')));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.botTraditionalUsages,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.botTraditionalNotice,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AfColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          plantsAsync.maybeWhen(
            data: (plants) {
              final withUsages = plants
                  .where((p) => p.traditionalUsages.isNotEmpty)
                  .toList();
              if (withUsages.isEmpty) {
                return Text(
                  l10n.botEmpty,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: [
                  for (final plant in withUsages) ...[
                    _UsagePrecautionCard(plant: plant),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
            orElse: () => const SizedBox(
              height: 80,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentBotany),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrecautionsTab extends ConsumerWidget {
  const _PrecautionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final plantsAsync =
        ref.watch(botanicalPlantsProvider((category: '', region: '', query: '')));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AfColors.accentWarningSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.botNoConsumptionValidation,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AfColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          plantsAsync.maybeWhen(
            data: (plants) {
              final withPrecautions =
                  plants.where((p) => p.precautions.isNotEmpty).toList();
              if (withPrecautions.isEmpty) {
                return Text(
                  l10n.botEmpty,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: [
                  for (final plant in withPrecautions) ...[
                    _UsagePrecautionCard(
                      plant: plant,
                      showSafetyChip: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
            orElse: () => const SizedBox(
              height: 80,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentBotany),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsagePrecautionCard extends StatelessWidget {
  final BotanicalPlant plant;
  final bool showSafetyChip;

  const _UsagePrecautionCard({
    required this.plant,
    this.showSafetyChip = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = showSafetyChip ? plant.precautions : plant.traditionalUsages;

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/app/botanique/plante/${plant.slug}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plant.commonName ?? plant.scientificName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                  if (showSafetyChip && !plant.safetyEstablished)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AfColors.accentWarningSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.botSafetyNotEstablished,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AfColors.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 7),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: AfColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      context.push('/app/botanique/plante/${plant.slug}'),
                  icon: const Icon(
                    Icons.arrow_forward,
                    size: 15,
                    color: AfColors.brandPrimary,
                  ),
                  label: Text(
                    l10n.botViewMore,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AfColors.brandPrimary,
                    ),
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
