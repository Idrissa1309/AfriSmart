import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../data/botany_dto.dart';
import '../providers/botany_providers.dart';
import 'botanical_home_page.dart';

const _proofLevels = [
  'alimentaire',
  'traditionnelle',
  'etudes_scientifiques',
  'preuve_clinique',
];

class PlantDetailPage extends ConsumerWidget {
  final String slug;

  const PlantDetailPage({super.key, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final plantAsync = ref.watch(plantDetailProvider(slug));

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(
        backgroundColor: AfColors.page,
        foregroundColor: AfColors.textPrimary,
        elevation: 0,
        title: plantAsync.maybeWhen(
          data: (plant) => Text(
            plant.scientificName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              color: AfColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: plantAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AfColors.accentBotany)),
        error: (error, stackTrace) => Center(
          child: AfEmptyState(
            icon: Icons.cloud_off_outlined,
            message: l10n.errorNetwork,
          ),
        ),
        data: (plant) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            _PlantHeader(plant: plant),
            if (!plant.safetyEstablished) ...[
              const SizedBox(height: 16),
              _SafetyBanner(),
            ],
            const SizedBox(height: 16),
            _AdvisoryBanner(message: l10n.botNoConsumptionValidation),
            if (plant.benefits.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: _BenefitsSection(benefits: plant.benefits),
              ),
            ],
            if (plant.traditionalUsages.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(
                      icon: Icons.history_edu_outlined,
                      iconColor: AfColors.accentBotany,
                      title: l10n.botTraditionalUsages,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.botTraditionalNotice,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BulletList(
                      items: plant.traditionalUsages,
                      color: AfColors.accentBotany,
                    ),
                  ],
                ),
              ),
            ],
            if (plant.precautions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AfColors.accentWarningSoft,
                  borderRadius: BorderRadius.circular(AfRadii.card),
                  border:
                      Border.all(color: AfColors.accentWarning.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_outlined,
                            color: AfColors.accentWarning, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.botPrecautions,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AfColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.botPrecautionsNotice,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BulletList(
                      items: plant.precautions,
                      color: AfColors.accentWarning,
                      textColor: AfColors.textPrimary,
                    ),
                  ],
                ),
              ),
            ],
            if (plant.preparations.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(
                      icon: Icons.soup_kitchen_outlined,
                      iconColor: AfColors.brandPrimary,
                      title: l10n.botPreparations,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.botPreparationsNotice,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AfColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final (index, preparation) in plant.preparations.indexed) ...[
                      if (index > 0) const SizedBox(height: 16),
                      _PreparationBlock(preparation: preparation),
                    ],
                  ],
                ),
              ),
            ],
            if (plant.sources.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(
                      icon: Icons.menu_book_outlined,
                      iconColor: AfColors.brandPrimary,
                      title: l10n.botSources,
                    ),
                    const SizedBox(height: 12),
                    for (final (index, source) in plant.sources.indexed) ...[
                      if (index > 0) const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.verified_outlined,
                                color: AfColors.brandPrimary, size: 16),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  source.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AfColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  source.publisher,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AfColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlantHeader extends StatelessWidget {
  final BotanicalPlant plant;

  const _PlantHeader({required this.plant});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final publishedAt = plant.publishedAt;
    final reviewedAt = plant.reviewedAt;
    final nextRevisionDate = plant.nextRevisionDate;
    final dates = <String>[
      if (publishedAt != null) l10n.healthPublishedOn(formatDate(publishedAt)),
      if (reviewedAt != null) l10n.healthLastReview(formatDate(reviewedAt)),
      if (nextRevisionDate != null)
        l10n.healthNextReview(formatDate(nextRevisionDate)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 10),
        Text(
          plant.scientificName,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
            color: AfColors.textPrimary,
          ),
        ),
        if ((plant.commonName ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            plant.commonName!,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AfColors.textPrimary,
            ),
          ),
        ],
        if ((plant.family ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            l10n.botFamily(plant.family!),
            style: const TextStyle(
              fontSize: 13,
              color: AfColors.textSecondary,
            ),
          ),
        ],
        if ((plant.nameWolof ?? '').isNotEmpty ||
            (plant.namePulaar ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if ((plant.nameWolof ?? '').isNotEmpty)
                _LocalNameChip(label: l10n.botWolofLabel, value: plant.nameWolof!),
              if ((plant.namePulaar ?? '').isNotEmpty)
                _LocalNameChip(label: l10n.botPulaarLabel, value: plant.namePulaar!),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Text(
          plant.description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AfColors.textSecondary,
          ),
        ),
        if ((plant.habitat ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.botHabitat(plant.habitat!),
            style: const TextStyle(
              fontSize: 13,
              color: AfColors.textSecondary,
            ),
          ),
        ],
        if (dates.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            dates.join(' · '),
            style: const TextStyle(
              fontSize: 12,
              color: AfColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _LocalNameChip extends StatelessWidget {
  final String label;
  final String value;

  const _LocalNameChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AfColors.border),
      ),
      child: Text(
        '$label : $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AfColors.textPrimary,
        ),
      ),
    );
  }
}

class _SafetyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.accentHealthSoft,
        borderRadius: BorderRadius.circular(AfRadii.card),
        border: Border.all(color: AfColors.accentHealth.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.health_and_safety_outlined,
              color: AfColors.accentHealth, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.botSafetyNotEstablished,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.botSafetyNotice,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AfColors.textSecondary,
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

class _AdvisoryBanner extends StatelessWidget {
  final String message;

  const _AdvisoryBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AfColors.brandPrimarySoft,
        borderRadius: BorderRadius.circular(AfRadii.card),
        border: Border.all(color: AfColors.brandPrimary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AfColors.brandPrimary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AfColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;

  const _SectionTitle({
    required this.icon,
    required this.iconColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  final List<String> items;
  final Color color;
  final Color? textColor;

  const _BulletList({
    required this.items,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(Icons.circle, size: 6, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: textColor ?? AfColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

Color _proofLevelColor(String level) => switch (level) {
      'alimentaire' => AfColors.brandPrimary,
      'traditionnelle' => AfColors.accentBotany,
      'etudes_scientifiques' => AfColors.accentAi,
      _ => AfColors.brandPrimaryDark,
    };

class _BenefitsSection extends StatelessWidget {
  final List<PlantBenefit> benefits;

  const _BenefitsSection({required this.benefits});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = <Widget>[];
    for (final level in _proofLevels) {
      final group = benefits.where((b) => b.level == level).toList();
      if (group.isEmpty) continue;
      final color = _proofLevelColor(level);
      sections.addAll([
        _LevelBadge(
          label: benefitLevelLabel(l10n, level),
          color: color,
        ),
        const SizedBox(height: 8),
        _BulletList(
          items: group.map((b) => b.label).toList(),
          color: color,
        ),
        const SizedBox(height: 12),
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          icon: Icons.spa_outlined,
          iconColor: AfColors.accentBotany,
          title: l10n.botBenefits,
        ),
        const SizedBox(height: 12),
        ...sections,
      ],
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _LevelBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _PreparationBlock extends StatelessWidget {
  final PlantPreparation preparation;

  const _PreparationBlock({required this.preparation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AfColors.page,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AfColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            preparation.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
          ),
          if (preparation.ingredients.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.botIngredients,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AfColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            _BulletList(items: preparation.ingredients, color: AfColors.brandPrimary),
          ],
          if (preparation.steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.botSteps,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AfColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            _BulletList(items: preparation.steps, color: AfColors.brandPrimary),
          ],
        ],
      ),
    );
  }
}
