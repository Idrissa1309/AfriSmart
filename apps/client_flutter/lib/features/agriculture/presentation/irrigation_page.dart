import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../data/agri_dto.dart';
import '../providers/agri_providers.dart';

const _systemEfficiencies = [
  ('goutte_a_goutte', 0.9),
  ('aspersion', 0.75),
  ('gravitaire', 0.5),
];

String _systemLabel(AppLocalizations l10n, String code) => switch (code) {
      'goutte_a_goutte' => l10n.irrSystemDrip,
      'aspersion' => l10n.irrSystemSprinkler,
      'gravitaire' => l10n.irrSystemGravity,
      _ => code,
    };

double? _parseDouble(String raw) {
  if (raw.trim().isEmpty) return null;
  return double.tryParse(raw.trim().replaceAll(',', '.'));
}

class IrrigationPage extends ConsumerStatefulWidget {
  const IrrigationPage({super.key});

  @override
  ConsumerState<IrrigationPage> createState() => _IrrigationPageState();
}

class _IrrigationPageState extends ConsumerState<IrrigationPage> {
  final _formKey = GlobalKey<FormState>();
  final _kcCtrl = TextEditingController();
  final _et0Ctrl = TextEditingController();
  final _rainCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  String? _system;
  bool _busy = false;
  IrrigationEstimate? _result;
  String? _error;

  @override
  void dispose() {
    _kcCtrl.dispose();
    _et0Ctrl.dispose();
    _rainCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _estimate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(agricultureRepositoryProvider)
          .estimateIrrigation(
                kc: _parseDouble(_kcCtrl.text)!,
                et0Mm: _parseDouble(_et0Ctrl.text)!,
                effectiveRainMm: _parseDouble(_rainCtrl.text) ?? 0.0,
                areaHa: _parseDouble(_areaCtrl.text),
                efficiency:
                    _system == null ? null : _efficiencyOf(_system!),
              );
      setState(() => _result = result);
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      setState(() => _busy = false);
    }
  }

  double _efficiencyOf(String code) => _systemEfficiencies
      .firstWhere((entry) => entry.$1 == code)
      .$2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AfColors.brandPrimarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: AfColors.brandPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.irrTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AfColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.irrSubtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AfColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                AfTextField(
                  label: l10n.irrKc,
                  controller: _kcCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.notEmpty,
                ),
                const SizedBox(height: 12),
                AfTextField(
                  label: l10n.irrEt0,
                  controller: _et0Ctrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.notEmpty,
                ),
                const SizedBox(height: 12),
                AfTextField(
                  label: l10n.irrRain,
                  controller: _rainCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                AfTextField(
                  label: l10n.irrArea,
                  controller: _areaCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _system,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.irrSystem,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.irrSystemNone),
                    ),
                    for (final (code, _) in _systemEfficiencies)
                      DropdownMenuItem<String?>(
                        value: code,
                        child: Text(_systemLabel(l10n, code)),
                      ),
                  ],
                  onChanged: (picked) => setState(() => _system = picked),
                ),
                const SizedBox(height: 20),
                AfButton(
                  label: l10n.irrEstimate,
                  loading: _busy,
                  onPressed: _estimate,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: const TextStyle(fontSize: 13, color: AfColors.error),
                  ),
                ],
                if (_result != null) ...[
                  const SizedBox(height: 24),
                  _ResultCard(result: _result!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final IrrigationEstimate result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final etcUnit = result.units['etc'] ?? 'mm/jour';
    final volumeUnit = result.units['volume'] ?? 'm³';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(AfRadii.card),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResultRow(
            label: l10n.irrResultEtc,
            value: '${result.etcMmPerDay} $etcUnit',
          ),
          const SizedBox(height: 8),
          _ResultRow(
            label: l10n.irrResultNet,
            value: '${result.netNeedMm} $etcUnit',
          ),
          if (result.grossNeedMm != null) ...[
            const SizedBox(height: 8),
            _ResultRow(
              label: l10n.irrResultGross,
              value: '${result.grossNeedMm} $etcUnit',
            ),
          ],
          if (result.volumeM3 != null) ...[
            const SizedBox(height: 8),
            _ResultRow(
              label: l10n.irrResultVolume,
              value: '${result.volumeM3} $volumeUnit',
            ),
          ],
          if (result.missingData.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AfColors.accentWarningSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.irrMissingData,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AfColors.accentWarning,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final item in result.missingData)
                    Text(
                      '• $item',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AfColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.irrHypotheses,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          for (final hypothesis in result.hypotheses)
            Text(
              '• $hypothesis',
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AfColors.textSecondary,
              ),
            ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AfColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              result.warning,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AfColors.brandPrimaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;

  const _ResultRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AfColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AfColors.brandPrimary,
          ),
        ),
      ],
    );
  }
}
