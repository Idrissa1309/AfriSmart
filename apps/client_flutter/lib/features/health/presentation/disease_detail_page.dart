import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../data/health_dto.dart';
import '../providers/health_providers.dart';
import 'health_home_page.dart';

class DiseaseDetailPage extends ConsumerWidget {
  final String slug;

  const DiseaseDetailPage({super.key, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final diseaseAsync = ref.watch(diseaseDetailProvider(slug));

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(
        backgroundColor: AfColors.page,
        foregroundColor: AfColors.textPrimary,
        elevation: 0,
        title: diseaseAsync.maybeWhen(
          data: (disease) => Text(
            disease.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: diseaseAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AfColors.accentHealth)),
        error: (error, stackTrace) => Center(
          child: AfEmptyState(
            icon: Icons.cloud_off_outlined,
            message: l10n.errorNetwork,
          ),
        ),
        data: (disease) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            _MetaHeader(disease: disease),
            if (disease.warningSigns.isNotEmpty) ...[
              const SizedBox(height: 16),
              _WarningSignsCard(warningSigns: disease.warningSigns),
            ],
            if (disease.symptoms.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: _BulletSection(
                  icon: Icons.sick_outlined,
                  iconColor: AfColors.accentHealth,
                  title: l10n.healthSymptoms,
                  items: disease.symptoms,
                ),
              ),
            ],
            if (disease.prevention.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: _BulletSection(
                  icon: Icons.health_and_safety_outlined,
                  iconColor: AfColors.brandPrimary,
                  title: l10n.healthPrevention,
                  items: disease.prevention,
                ),
              ),
            ],
            if ((disease.nutrition ?? '').isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.restaurant_outlined,
                            color: AfColors.brandPrimary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n.healthNutrition,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AfColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      disease.nutrition!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AfColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (disease.sources.isNotEmpty) ...[
              const SizedBox(height: 16),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_outlined,
                            color: AfColors.brandPrimary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n.healthSources,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AfColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final (index, source) in disease.sources.indexed) ...[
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

class _MetaHeader extends StatelessWidget {
  final HealthDisease disease;

  const _MetaHeader({required this.disease});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final publishedAt = disease.publishedAt;
    final reviewedAt = disease.reviewedAt;
    final nextRevisionDate = disease.nextRevisionDate;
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
            color: AfColors.accentHealthSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            categoryLabel(l10n, disease.category),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AfColors.accentHealth,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          disease.summary,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AfColors.textSecondary,
          ),
        ),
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

class _WarningSignsCard extends StatelessWidget {
  final List<String> warningSigns;

  const _WarningSignsCard({required this.warningSigns});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.accentWarningSoft,
        borderRadius: BorderRadius.circular(AfRadii.card),
        border: Border.all(color: AfColors.accentWarning.withValues(alpha: 0.4)),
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
                  l10n.healthWarningSigns,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final sign in warningSigns)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.priority_high,
                        color: AfColors.accentWarning, size: 14),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sign,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AfColors.textPrimary,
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

class _BulletSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<String> items;

  const _BulletSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AfColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(Icons.circle, size: 6, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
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
      ],
    );
  }
}
