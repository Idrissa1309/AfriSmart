import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../data/health_dto.dart';
import '../providers/health_providers.dart';

const _categoryCodes = [
  'respiratoire',
  'cardiovasculaire',
  'metabolique',
  'digestive',
  'infectieuse',
  'dermatologique',
  'chronique',
];

String categoryLabel(AppLocalizations l10n, String code) => switch (code) {
      'respiratoire' => l10n.healthCatRespiratoire,
      'cardiovasculaire' => l10n.healthCatCardiovasculaire,
      'metabolique' => l10n.healthCatMetabolique,
      'digestive' => l10n.healthCatDigestive,
      'infectieuse' => l10n.healthCatInfectieuse,
      'dermatologique' => l10n.healthCatDermatologique,
      'chronique' => l10n.healthCatChronique,
      _ => code,
    };

final healthFilterProvider = StateProvider<DiseaseFilter>(
  (ref) => (category: '', query: ''),
);

class HealthHomePage extends ConsumerWidget {
  const HealthHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(healthFilterProvider);
    final diseasesAsync = ref.watch(healthDiseasesProvider(filter));
    final contactsAsync = ref.watch(emergencyContactsProvider(null));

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
                      color: AfColors.accentHealthSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.favorite_outline,
                      color: AfColors.accentHealth,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.navSante,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.phTitle,
                    onPressed: () => context.push('/app/sante/personnel'),
                    icon: const Icon(Icons.monitor_heart_outlined,
                        color: AfColors.accentHealth),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.healthSubtitle,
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
                label: l10n.healthSearchHint,
                prefixIcon: Icons.search,
                onChanged: (value) => ref.read(healthFilterProvider.notifier).state =
                    (category: filter.category, query: value.trim()),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _CategoryChip(
                    label: l10n.healthAllCategories,
                    selected: filter.category.isEmpty,
                    onTap: () => ref.read(healthFilterProvider.notifier).state =
                        (category: '', query: filter.query),
                  ),
                  const SizedBox(width: 8),
                  for (final code in _categoryCodes) ...[
                    _CategoryChip(
                      label: categoryLabel(l10n, code),
                      selected: filter.category == code,
                      onTap: () => ref.read(healthFilterProvider.notifier).state =
                          (category: code, query: filter.query),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            contactsAsync.maybeWhen(
              data: (contacts) => contacts.isEmpty
                  ? const SizedBox.shrink()
                  : _EmergencyContactsSection(contacts: contacts),
              orElse: () => const SizedBox.shrink(),
            ),
            Expanded(
              child: diseasesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AfColors.accentHealth),
                ),
                error: (error, stackTrace) => Center(
                  child: AfEmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: l10n.errorNetwork,
                    action: AfButton(
                      label: l10n.healthRetry,
                      expanded: false,
                      onPressed: () =>
                          ref.invalidate(healthDiseasesProvider(filter)),
                    ),
                  ),
                ),
                data: (diseases) {
                  if (diseases.isEmpty) {
                    return AfEmptyState(
                      icon: Icons.favorite_outline,
                      message: l10n.healthEmpty,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    itemCount: diseases.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _DiseaseCard(disease: diseases[index]),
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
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
      selectedColor: AfColors.accentHealth,
      checkmarkColor: Colors.white,
      backgroundColor: AfColors.surface,
      side: const BorderSide(color: AfColors.border),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}

class _EmergencyContactsSection extends StatelessWidget {
  final List<EmergencyContact> contacts;

  const _EmergencyContactsSection({required this.contacts});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emergency_outlined,
                  color: AfColors.accentHealth, size: 18),
              const SizedBox(width: 8),
              Text(
                l10n.healthEmergency,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AfColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 24),
              itemCount: contacts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _EmergencyContactCard(
                contact: contacts[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final EmergencyContact contact;

  const _EmergencyContactCard({required this.contact});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AfColors.accentHealthSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AfColors.accentHealth.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.phone_in_talk_outlined,
              color: AfColors.accentHealth, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  contact.phone,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AfColors.accentHealth,
                  ),
                ),
                if ((contact.description ?? '').isNotEmpty)
                  Text(
                    contact.description!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AfColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiseaseCard extends StatelessWidget {
  final HealthDisease disease;

  const _DiseaseCard({required this.disease});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(AfRadii.card),
      child: InkWell(
        onTap: () => context.push('/app/sante/maladie/${disease.slug}'),
        borderRadius: BorderRadius.circular(AfRadii.card),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AfRadii.card),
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
                      disease.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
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
                ],
              ),
              const SizedBox(height: 8),
              Text(
                disease.summary,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AfColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
