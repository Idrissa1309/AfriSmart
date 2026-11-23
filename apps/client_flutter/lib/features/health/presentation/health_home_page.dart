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

enum _HealthTab { maladies, prevention, nutrition }

class HealthHomePage extends ConsumerStatefulWidget {
  const HealthHomePage({super.key});

  @override
  ConsumerState<HealthHomePage> createState() => _HealthHomePageState();
}

class _HealthHomePageState extends ConsumerState<HealthHomePage> {
  _HealthTab _tab = _HealthTab.maladies;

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
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.healthTitle,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.healthSubtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ],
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
            const SizedBox(height: 14),
            _HealthTabBar(
              active: _tab,
              onSelect: (value) => setState(() => _tab = value),
            ),
            Expanded(
              child: switch (_tab) {
                _HealthTab.maladies => const _MaladiesTab(),
                _HealthTab.prevention => const _PreventionTab(),
                _HealthTab.nutrition => const _NutritionTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthTabBar extends StatelessWidget {
  final _HealthTab active;
  final ValueChanged<_HealthTab> onSelect;

  const _HealthTabBar({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = {
      _HealthTab.maladies: l10n.healthTabDiseases,
      _HealthTab.prevention: l10n.healthPrevention,
      _HealthTab.nutrition: l10n.healthNutrition,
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
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.transparent)),
                    ),
                    foregroundDecoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: entry.key == active
                              ? AfColors.accentHealth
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
                            ? AfColors.accentHealth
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

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  final EdgeInsets padding;

  const _InfoCard({required this.title, required this.child})
      : padding = const EdgeInsets.all(20);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BulletTip extends StatelessWidget {
  final String text;

  const _BulletTip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6, color: AfColors.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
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

class _CheckTip extends StatelessWidget {
  final String text;

  const _CheckTip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: AfColors.brandPrimary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AfColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedDiseaseCard extends StatelessWidget {
  final HealthDisease disease;

  const _FeaturedDiseaseCard({required this.disease});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lower = disease.title.toLowerCase();
    final isMosquito = lower.contains('palud') ||
        lower.contains('malaria') ||
        lower.contains('dengue') ||
        lower.contains('zika');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  disease.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  disease.summary,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: AfColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: AfColors.brandPrimary,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () =>
                        context.push('/app/sante/maladie/${disease.slug}'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.healthViewDetails,
                            style: const TextStyle(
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
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isMosquito ? Colors.white : AfColors.accentHealthSoft,
              border: Border.all(color: const Color(0xFF93C5FD), width: 2),
            ),
            padding: const EdgeInsets.all(12),
            child: isMosquito
                ? ClipOval(
                    child: Image.asset(
                      'assets/images/mosquito.png',
                      fit: BoxFit.cover,
                    ),
                  )
                : const Icon(
                    Icons.favorite_outline,
                    size: 44,
                    color: AfColors.accentHealth,
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactsCard extends ConsumerWidget {
  const _EmergencyContactsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final contactsAsync = ref.watch(emergencyContactsProvider(null));

    return _InfoCard(
      title: l10n.healthEmergency,
      child: contactsAsync.maybeWhen(
        data: (contacts) {
          if (contacts.isEmpty) {
            return Text(
              l10n.healthNoEmergency,
              style: const TextStyle(
                fontSize: 14,
                color: AfColors.textSecondary,
              ),
            );
          }
          return Column(
            children: [
              for (final contact in contacts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E293B),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _contactIcon(contact.category),
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: contact.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AfColors.textPrimary,
                            ),
                            children: [
                              const TextSpan(text: ' : '),
                              TextSpan(
                                text: contact.phone,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AfColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
        orElse: () => const SizedBox(
          height: 40,
          child: Center(
            child: CircularProgressIndicator(color: AfColors.accentHealth),
          ),
        ),
      ),
    );
  }

  IconData _contactIcon(String category) => switch (category) {
        'ambulance' => Icons.local_hospital_outlined,
        'pharmacie' => Icons.local_pharmacy_outlined,
        'centre' => Icons.place_outlined,
        _ => Icons.phone_in_talk_outlined,
      };
}

class _MaladiesTab extends ConsumerWidget {
  const _MaladiesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(healthFilterProvider);
    final diseasesAsync = ref.watch(healthDiseasesProvider(filter));
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          diseasesAsync.when(
            loading: () => const SizedBox(
              height: 180,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentHealth),
              ),
            ),
            error: (error, stackTrace) => AfEmptyState(
              icon: Icons.cloud_off_outlined,
              message: l10n.errorNetwork,
              action: AfButton(
                label: l10n.healthRetry,
                expanded: false,
                onPressed: () =>
                    ref.invalidate(healthDiseasesProvider(filter)),
              ),
            ),
            data: (diseases) {
              if (diseases.isEmpty) {
                return AfEmptyState(
                  icon: Icons.favorite_outline,
                  message: l10n.healthEmpty,
                );
              }
              final featured = _pickFeatured(diseases);
              return width >= 900
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _FeaturedDiseaseCard(disease: featured),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: _InfoCard(
                            title: l10n.healthConsultTitle,
                            child: Column(
                              children: [
                                _BulletTip(text: l10n.healthTipPrepare),
                                _BulletTip(text: l10n.healthTipCarry),
                                _BulletTip(text: l10n.healthTipAsk),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _FeaturedDiseaseCard(disease: featured),
                        const SizedBox(height: 16),
                        _InfoCard(
                          title: l10n.healthConsultTitle,
                          child: Column(
                            children: [
                              _BulletTip(text: l10n.healthTipPrepare),
                              _BulletTip(text: l10n.healthTipCarry),
                              _BulletTip(text: l10n.healthTipAsk),
                            ],
                          ),
                        ),
                      ],
                    );
            },
          ),
          const SizedBox(height: 16),
          width >= 900
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _InfoCard(
                        title: l10n.healthPreventionTips,
                        child: Column(
                          children: [
                            _CheckTip(text: l10n.healthTipNet),
                            _CheckTip(text: l10n.healthTipStagnant),
                            _CheckTip(text: l10n.healthTipPro),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(child: _EmergencyContactsCard()),
                  ],
                )
              : Column(
                  children: [
                    _InfoCard(
                      title: l10n.healthPreventionTips,
                      child: Column(
                        children: [
                          _CheckTip(text: l10n.healthTipNet),
                          _CheckTip(text: l10n.healthTipStagnant),
                          _CheckTip(text: l10n.healthTipPro),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _EmergencyContactsCard(),
                  ],
                ),
          const SizedBox(height: 24),
          AfTextField(
            label: l10n.healthSearchHint,
            prefixIcon: Icons.search,
            onChanged: (value) =>
                ref.read(healthFilterProvider.notifier).state =
                    (category: filter.category, query: value.trim()),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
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
          const SizedBox(height: 12),
          diseasesAsync.when(
            loading: () => const SizedBox(
              height: 120,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentHealth),
              ),
            ),
            error: (error, stackTrace) => const SizedBox.shrink(),
            data: (diseases) {
              if (diseases.isEmpty) {
                return Text(
                  l10n.noResults,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: [
                  for (final disease in diseases) ...[
                    _DiseaseCard(disease: disease),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  HealthDisease _pickFeatured(List<HealthDisease> diseases) {
    for (final disease in diseases) {
      final lower = disease.title.toLowerCase();
      if (lower.contains('palud') || lower.contains('malaria')) {
        return disease;
      }
    }
    return diseases.first;
  }
}

class _PreventionTab extends StatelessWidget {
  const _PreventionTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;

    final prevention = _InfoCard(
      title: l10n.healthPreventionTips,
      child: Column(
        children: [
          _CheckTip(text: l10n.healthTipNet),
          _CheckTip(text: l10n.healthTipStagnant),
          _CheckTip(text: l10n.healthTipPro),
        ],
      ),
    );

    final consultation = _InfoCard(
      title: l10n.healthConsultTitle,
      child: Column(
        children: [
          _BulletTip(text: l10n.healthTipPrepare),
          _BulletTip(text: l10n.healthTipCarry),
          _BulletTip(text: l10n.healthTipAsk),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: width >= 900
          ? Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: prevention),
                    const SizedBox(width: 16),
                    Expanded(child: consultation),
                  ],
                ),
                const SizedBox(height: 16),
                const _EmergencyContactsCard(),
              ],
            )
          : Column(
              children: [
                prevention,
                const SizedBox(height: 16),
                consultation,
                const SizedBox(height: 16),
                const _EmergencyContactsCard(),
              ],
            ),
    );
  }
}

class _NutritionTab extends ConsumerWidget {
  const _NutritionTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final diseasesAsync =
        ref.watch(healthDiseasesProvider((category: '', query: '')));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoCard(
            title: l10n.healthNutritionTips,
            child: Column(
              children: [
                _CheckTip(text: l10n.healthTipVariety),
                _CheckTip(text: l10n.healthTipWater),
                _CheckTip(text: l10n.healthTipSeason),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.healthNutrition,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          diseasesAsync.maybeWhen(
            data: (diseases) {
              final withNutrition =
                  diseases.where((d) => (d.nutrition ?? '').isNotEmpty).toList();
              if (withNutrition.isEmpty) {
                return Text(
                  l10n.healthEmpty,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textSecondary,
                  ),
                );
              }
              return Column(
                children: [
                  for (final disease in withNutrition) ...[
                    _DiseaseCard(disease: disease),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
            orElse: () => const SizedBox(
              height: 80,
              child: Center(
                child:
                    CircularProgressIndicator(color: AfColors.accentHealth),
              ),
            ),
          ),
        ],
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
