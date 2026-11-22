import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../data/health_dto.dart';
import '../providers/health_providers.dart';

const _metricCodes = [
  'poids',
  'tension_systolique',
  'tension_diastolique',
  'temperature',
  'glycemie',
];

const _metricUnits = {
  'poids': 'kg',
  'tension_systolique': 'mmHg',
  'tension_diastolique': 'mmHg',
  'temperature': '°C',
  'glycemie': 'g/L',
};

String metricLabel(AppLocalizations l10n, String code) => switch (code) {
      'poids' => l10n.phMetricPoids,
      'tension_systolique' => l10n.phMetricTensionSys,
      'tension_diastolique' => l10n.phMetricTensionDia,
      'temperature' => l10n.phMetricTemperature,
      'glycemie' => l10n.phMetricGlycemie,
      _ => code,
    };

String _todayIso() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

class PersonalHealthPage extends ConsumerWidget {
  const PersonalHealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final consentAsync = ref.watch(healthConsentProvider);

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: consentAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AfColors.accentHealth),
          ),
          error: (error, stackTrace) => Center(
            child: AfEmptyState(
              icon: Icons.cloud_off_outlined,
              message: error is ApiException ? error.message : l10n.errorNetwork,
              action: AfButton(
                label: l10n.healthRetry,
                expanded: false,
                onPressed: () => ref.invalidate(healthConsentProvider),
              ),
            ),
          ),
          data: (consent) => consent
              ? const _ConsentedView()
              : _ConsentGate(
                  onGranted: () => ref.invalidate(healthConsentProvider),
                ),
        ),
      ),
    );
  }
}

class _ConsentGate extends ConsumerStatefulWidget {
  final VoidCallback onGranted;

  const _ConsentGate({required this.onGranted});

  @override
  ConsumerState<_ConsentGate> createState() => _ConsentGateState();
}

class _ConsentGateState extends ConsumerState<_ConsentGate> {
  bool _busy = false;

  Future<void> _grant() async {
    setState(() => _busy = true);
    try {
      await ref.read(healthRepositoryProvider).setHealthConsent(true);
      widget.onGranted();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error.message)));
      }
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AfColors.accentHealthSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  color: AfColors.accentHealth,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.phTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.phConsentTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AfColors.surface,
              borderRadius: BorderRadius.circular(AfRadii.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.phConsentText,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AfColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                AfButton(
                  label: l10n.phConsentSwitch,
                  loading: _busy,
                  onPressed: _grant,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentedView extends ConsumerWidget {
  const _ConsentedView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notesAsync = ref.watch(personalNotesProvider);
    final measuresAsync = ref.watch(personalMeasurementsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AfColors.accentHealthSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  color: AfColors.accentHealth,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.phTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: true,
                activeThumbColor: AfColors.accentHealth,
                onChanged: (value) async {
                  if (value) return;
                  try {
                    await ref
                        .read(healthRepositoryProvider)
                        .setHealthConsent(false);
                    ref.invalidate(healthConsentProvider);
                  } on ApiException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(error.message)));
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.phSubtitle,
            style: const TextStyle(
              fontSize: 15,
              color: AfColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AfColors.accentHealthSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.phPrivateBanner,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AfColors.accentHealth,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader(
            title: l10n.phNotes,
            actionLabel: l10n.phAddNote,
            onAction: () => _showNoteSheet(context, ref),
          ),
          const SizedBox(height: 12),
          notesAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AfColors.accentHealth),
            ),
            error: (error, stackTrace) => Text(
              error is ApiException ? error.message : l10n.errorNetwork,
              style: const TextStyle(fontSize: 13, color: AfColors.error),
            ),
            data: (notes) => notes.isEmpty
                ? _EmptyLine(message: l10n.phEmptyNotes)
                : Column(
                    children: [
                      for (final note in notes) _NoteCard(note: note),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
          _SectionHeader(
            title: l10n.phMeasures,
            actionLabel: l10n.phAddMeasure,
            onAction: () => _showMeasurementSheet(context, ref),
          ),
          const SizedBox(height: 12),
          measuresAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AfColors.accentHealth),
            ),
            error: (error, stackTrace) => Text(
              error is ApiException ? error.message : l10n.errorNetwork,
              style: const TextStyle(fontSize: 13, color: AfColors.error),
            ),
            data: (measures) => measures.isEmpty
                ? _EmptyLine(message: l10n.phEmptyMeasures)
                : Column(
                    children: [
                      for (final measure in measures)
                        _MeasurementCard(measurement: measure),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add, size: 18),
          label: Text(actionLabel),
          style: TextButton.styleFrom(foregroundColor: AfColors.accentHealth),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(AfRadii.card),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: AfColors.textSecondary),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final PersonalNote note;

  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(AfRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title?.isNotEmpty == true
                      ? note.title!
                      : l10n.phNoteUntitled,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.phDelete,
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AfColors.accentHealth),
                onPressed: () async {
                  await ref
                      .read(healthRepositoryProvider)
                      .deletePersonalNote(note.id);
                  ref.invalidate(personalNotesProvider);
                },
              ),
            ],
          ),
          Text(
            note.body,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AfColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            note.recordedAt,
            style: const TextStyle(fontSize: 12, color: AfColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MeasurementCard extends ConsumerWidget {
  final PersonalMeasurement measurement;

  const _MeasurementCard({required this.measurement});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(AfRadii.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metricLabel(l10n, measurement.metric),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  measurement.measuredAt,
                  style: const TextStyle(
                      fontSize: 12, color: AfColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '${measurement.value} ${measurement.unit}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AfColors.accentHealth,
            ),
          ),
          IconButton(
            tooltip: l10n.phDelete,
            icon: const Icon(Icons.delete_outline,
                size: 20, color: AfColors.accentHealth),
            onPressed: () async {
              await ref
                  .read(healthRepositoryProvider)
                  .deletePersonalMeasurement(measurement.id);
              ref.invalidate(personalMeasurementsProvider);
            },
          ),
        ],
      ),
    );
  }
}

Future<void> _showNoteSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final bodyCtrl = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AfRadii.card)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.phAddNote,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AfColors.brandPrimaryDark,
                ),
              ),
              const SizedBox(height: 20),
              AfTextField(label: l10n.phNoteTitle, controller: titleCtrl),
              const SizedBox(height: 12),
              AfTextField(
                label: l10n.phNoteBody,
                controller: bodyCtrl,
                validator: Validators.notEmpty,
              ),
              const SizedBox(height: 20),
              AfButton(
                label: l10n.phSave,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  try {
                    await ref.read(healthRepositoryProvider).createPersonalNote(
                          recordedAt: _todayIso(),
                          title: titleCtrl.text.trim().isEmpty
                              ? null
                              : titleCtrl.text.trim(),
                          body: bodyCtrl.text.trim(),
                        );
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                    ref.invalidate(personalNotesProvider);
                  } on ApiException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                            SnackBar(content: Text(error.message)));
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _showMeasurementSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final valueCtrl = TextEditingController();
  String metric = 'poids';
  String unit = _metricUnits[metric]!;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AfRadii.card)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.phAddMeasure,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AfColors.brandPrimaryDark,
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: metric,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.phMetricLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final code in _metricCodes)
                      DropdownMenuItem(
                          value: code, child: Text(metricLabel(l10n, code))),
                  ],
                  onChanged: (picked) => setSheetState(() {
                    metric = picked ?? metric;
                    unit = _metricUnits[metric]!;
                  }),
                ),
                const SizedBox(height: 12),
                AfTextField(
                  label: l10n.phValue,
                  controller: valueCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return l10n.phInvalidValue;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  '${l10n.phUnit} : $unit',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AfColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                AfButton(
                  label: l10n.phSave,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    try {
                      await ref
                          .read(healthRepositoryProvider)
                          .createPersonalMeasurement(
                            measuredAt: _todayIso(),
                            metric: metric,
                            value: double.parse(
                                valueCtrl.text.trim().replaceAll(',', '.')),
                            unit: unit,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      ref.invalidate(personalMeasurementsProvider);
                    } on ApiException catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                              SnackBar(content: Text(error.message)));
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
