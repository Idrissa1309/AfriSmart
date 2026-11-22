import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../providers/agri_providers.dart';

DateFormat get _sheetDateFormatter => DateFormat('dd/MM/yyyy');

class _AgriOption {
  final String value;
  final String label;
  const _AgriOption(this.value, this.label);
}

List<_AgriOption> _activityOptions(AppLocalizations l10n) => [
      _AgriOption('semis', l10n.typeSemis),
      _AgriOption('irrigation', l10n.typeIrrigation),
      _AgriOption('fertilisation', l10n.typeFertilisation),
      _AgriOption('traitement', l10n.typeTraitement),
      _AgriOption('desherbage', l10n.typeDesherbage),
      _AgriOption('recolte', l10n.typeRecolte),
      _AgriOption('autre', l10n.typeAutre),
    ];

List<_AgriOption> _unitOptions(AppLocalizations l10n) => [
      _AgriOption('kg', l10n.unitKg),
      _AgriOption('tonne', l10n.unitTonne),
      _AgriOption('sac', l10n.unitSac),
      _AgriOption('piece', l10n.unitPiece),
    ];

List<_AgriOption> _destinationOptions(AppLocalizations l10n) => [
      _AgriOption('autoconsommation', l10n.destAutoconsommation),
      _AgriOption('vente', l10n.destVente),
      _AgriOption('stock', l10n.destStock),
      _AgriOption('don', l10n.destDon),
      _AgriOption('transformation', l10n.destTransformation),
      _AgriOption('autre', l10n.destAutre),
    ];

List<_AgriOption> _categoryOptions(AppLocalizations l10n) => [
      _AgriOption('intrants', l10n.catIntrants),
      _AgriOption('main_oeuvre', l10n.catMainOeuvre),
      _AgriOption('equipement', l10n.catEquipement),
      _AgriOption('transport', l10n.catTransport),
      _AgriOption('autre', l10n.catAutre),
    ];

String activityLabel(AppLocalizations l10n, String type) {
  for (final option in _activityOptions(l10n)) {
    if (option.value == type) return option.label;
  }
  return type;
}

String unitLabel(AppLocalizations l10n, String unit) {
  for (final option in _unitOptions(l10n)) {
    if (option.value == unit) return option.label;
  }
  return unit;
}

String destinationLabel(AppLocalizations l10n, String destination) {
  for (final option in _destinationOptions(l10n)) {
    if (option.value == destination) return option.label;
  }
  return destination;
}

String categoryLabel(AppLocalizations l10n, String category) {
  for (final option in _categoryOptions(l10n)) {
    if (option.value == category) return option.label;
  }
  return category;
}

Future<T?> showAgriSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AfColors.brandPrimaryDark,
              ),
            ),
            const SizedBox(height: 20),
            Builder(builder: builder),
          ],
        ),
      ),
    ),
  );
}

void showAgriError(BuildContext context, Object error) {
  final message = error is ApiException ? error.message : error.toString();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Widget _sheetLabel(String text) {
  return Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AfColors.textPrimary,
    ),
  );
}

Widget _dropdownField({
  required String label,
  required String? value,
  required List<_AgriOption> options,
  required ValueChanged<String?> onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sheetLabel(label),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
        ),
        items: [
          for (final option in options)
            DropdownMenuItem(value: option.value, child: Text(option.label)),
        ],
        onChanged: onChanged,
      ),
    ],
  );
}

Widget _dateField({
  required BuildContext context,
  required String label,
  required DateTime? value,
  required ValueChanged<DateTime?> onChanged,
}) {
  final l10n = AppLocalizations.of(context)!;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sheetLabel(label),
      const SizedBox(height: 6),
      TextFormField(
        key: ValueKey<DateTime?>(value),
        initialValue: value == null ? null : _sheetDateFormatter.format(value),
        readOnly: true,
        decoration: InputDecoration(
          hintText: l10n.agriSelectDate,
          suffixIcon: const Icon(Icons.calendar_today_outlined,
              color: AfColors.textSecondary),
        ),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: value ?? DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          onChanged(picked);
        },
      ),
    ],
  );
}

double? _parseDouble(String raw) {
  if (raw.trim().isEmpty) return null;
  return double.tryParse(raw.trim().replaceAll(',', '.'));
}

Future<void> showCreateFarmSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final regionCtrl = TextEditingController();
  final localityCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewFarm,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.agriFarmNameLabel,
              controller: nameCtrl,
              validator: Validators.notEmpty,
            ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriRegion, controller: regionCtrl),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriLocality, controller: localityCtrl),
            const SizedBox(height: 12),
            AfTextField(
              label: l10n.agriSurfaceTotal,
              controller: areaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                setSheetState(() => busy = true);
                try {
                  await ref.read(farmsProvider.notifier).createFarm(
                        name: nameCtrl.text.trim(),
                        region: regionCtrl.text.trim().isEmpty
                            ? null
                            : regionCtrl.text.trim(),
                        locality: localityCtrl.text.trim().isEmpty
                            ? null
                            : localityCtrl.text.trim(),
                        totalAreaHa: _parseDouble(areaCtrl.text),
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showParcelSheet(
  BuildContext context,
  WidgetRef ref,
  String farmId,
) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final soilCtrl = TextEditingController();
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewParcel,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.agriParcelName,
              controller: nameCtrl,
              validator: Validators.notEmpty,
            ),
            const SizedBox(height: 12),
            AfTextField(
              label: l10n.agriParcelArea,
              controller: areaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriSoilType, controller: soilCtrl),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addParcel(
                        name: nameCtrl.text.trim(),
                        areaHa: _parseDouble(areaCtrl.text),
                        soilType: soilCtrl.text.trim().isEmpty
                            ? null
                            : soilCtrl.text.trim(),
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showCampaignSheet(
  BuildContext context,
  WidgetRef ref,
  String farmId,
) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final seasonCtrl = TextEditingController();
  DateTime? startDate;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewCampaign,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.agriCampaignName,
              controller: nameCtrl,
              validator: Validators.notEmpty,
            ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriSeason, controller: seasonCtrl),
            const SizedBox(height: 12),
            _dateField(
              context: context,
              label: l10n.agriStartDate,
              value: startDate,
              onChanged: (picked) => setSheetState(() => startDate = picked),
            ),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addCampaign(
                        name: nameCtrl.text.trim(),
                        season: seasonCtrl.text.trim().isEmpty
                            ? null
                            : seasonCtrl.text.trim(),
                        startDate: startDate,
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showPlantingSheet(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required String campaignId,
  required List<({String id, String name})> parcels,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final cropCtrl = TextEditingController();
  final varietyCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  String? parcelId;
  DateTime? sowingDate;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewCrop,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.agriCropName,
              controller: cropCtrl,
              validator: Validators.notEmpty,
            ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriVariety, controller: varietyCtrl),
            const SizedBox(height: 12),
            AfTextField(
              label: l10n.agriCropArea,
              controller: areaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            if (parcels.isNotEmpty)
              _dropdownField(
                label: l10n.agriParcelOptional,
                value: parcelId,
                options: [
                  for (final parcel in parcels) _AgriOption(parcel.id, parcel.name),
                ],
                onChanged: (picked) => setSheetState(() => parcelId = picked),
              ),
            const SizedBox(height: 12),
            _dateField(
              context: context,
              label: l10n.agriSowingDate,
              value: sowingDate,
              onChanged: (picked) => setSheetState(() => sowingDate = picked),
            ),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addPlanting(
                        campaignId: campaignId,
                        cropName: cropCtrl.text.trim(),
                        parcelId: parcelId,
                        variety: varietyCtrl.text.trim().isEmpty
                            ? null
                            : varietyCtrl.text.trim(),
                        areaHa: _parseDouble(areaCtrl.text),
                        sowingDate: sowingDate,
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showActivitySheet(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required String plantingId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final descriptionCtrl = TextEditingController();
  String? type;
  DateTime? date;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewActivity,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dropdownField(
              label: l10n.agriActivityType,
              value: type,
              options: _activityOptions(l10n),
              onChanged: (picked) => setSheetState(() => type = picked),
            ),
            const SizedBox(height: 12),
            _dateField(
              context: context,
              label: l10n.agriStartDate,
              value: date,
              onChanged: (picked) => setSheetState(() => date = picked),
            ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriDescription, controller: descriptionCtrl),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (type == null || date == null) {
                  if (formKey.currentState != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.errorGeneric)),
                    );
                  }
                  return;
                }
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addActivity(
                        plantingId: plantingId,
                        type: type!,
                        date: date!,
                        description: descriptionCtrl.text.trim().isEmpty
                            ? null
                            : descriptionCtrl.text.trim(),
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showHarvestSheet(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required String plantingId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final quantityCtrl = TextEditingController();
  String unit = 'kg';
  String destination = 'autoconsommation';
  DateTime? date;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewHarvest,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dateField(
              context: context,
              label: l10n.agriStartDate,
              value: date,
              onChanged: (picked) => setSheetState(() => date = picked),
            ),
            const SizedBox(height: 12),
            AfTextField(
              label: l10n.agriQuantity,
              controller: quantityCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (_parseDouble(value ?? '') == null ||
                    (_parseDouble(value ?? '') ?? 0) <= 0) {
                  return 'Renseignez une quantité positive';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _dropdownField(
              label: l10n.agriUnit,
              value: unit,
              options: _unitOptions(l10n),
              onChanged: (picked) => setSheetState(() => unit = picked ?? 'kg'),
            ),
            const SizedBox(height: 12),
            _dropdownField(
              label: l10n.agriDestination,
              value: destination,
              options: _destinationOptions(l10n),
              onChanged: (picked) =>
                  setSheetState(() => destination = picked ?? destination),
            ),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate() || date == null) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addHarvest(
                        plantingId: plantingId,
                        date: date!,
                        quantity: _parseDouble(quantityCtrl.text)!,
                        unit: unit,
                        destination: destination,
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showExpenseSheet(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required List<({String id, String name})> campaigns,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final amountCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  String category = 'intrants';
  String? campaignId;
  DateTime? date;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewExpense,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dropdownField(
              label: l10n.agriExpenses,
              value: category,
              options: _categoryOptions(l10n),
              onChanged: (picked) =>
                  setSheetState(() => category = picked ?? category),
            ),
            const SizedBox(height: 12),
            AfTextField(
              label: l10n.agriAmount,
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = _parseDouble(value ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Renseignez un montant positif';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _dateField(
              context: context,
              label: l10n.agriStartDate,
              value: date,
              onChanged: (picked) => setSheetState(() => date = picked),
            ),
            const SizedBox(height: 12),
            if (campaigns.isNotEmpty)
              _dropdownField(
                label: l10n.agriCampaignOptional,
                value: campaignId,
                options: [
                  for (final campaign in campaigns)
                    _AgriOption(campaign.id, campaign.name),
                ],
                onChanged: (picked) => setSheetState(() => campaignId = picked),
              ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriDescription, controller: descriptionCtrl),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate() || date == null) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addExpense(
                        category: category,
                        amount: _parseDouble(amountCtrl.text)!,
                        date: date!,
                        campaignId: campaignId,
                        description: descriptionCtrl.text.trim().isEmpty
                            ? null
                            : descriptionCtrl.text.trim(),
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showRevenueSheet(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required List<({String id, String name})> campaigns,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final amountCtrl = TextEditingController();
  final sourceCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  String? campaignId;
  DateTime? date;
  var busy = false;

  await showAgriSheet(
    context,
    title: l10n.agriNewRevenue,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.agriAmount,
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = _parseDouble(value ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Renseignez un montant positif';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _dateField(
              context: context,
              label: l10n.agriStartDate,
              value: date,
              onChanged: (picked) => setSheetState(() => date = picked),
            ),
            const SizedBox(height: 12),
            if (campaigns.isNotEmpty)
              _dropdownField(
                label: l10n.agriCampaignOptional,
                value: campaignId,
                options: [
                  for (final campaign in campaigns)
                    _AgriOption(campaign.id, campaign.name),
                ],
                onChanged: (picked) => setSheetState(() => campaignId = picked),
              ),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriSource, controller: sourceCtrl),
            const SizedBox(height: 12),
            AfTextField(label: l10n.agriDescription, controller: descriptionCtrl),
            const SizedBox(height: 20),
            AfButton(
              label: l10n.agriSave,
              loading: busy,
              onPressed: () async {
                if (!formKey.currentState!.validate() || date == null) return;
                setSheetState(() => busy = true);
                try {
                  await ref
                      .read(farmDetailProvider(farmId).notifier)
                      .addRevenue(
                        amount: _parseDouble(amountCtrl.text)!,
                        date: date!,
                        campaignId: campaignId,
                        source: sourceCtrl.text.trim().isEmpty
                            ? null
                            : sourceCtrl.text.trim(),
                        description: descriptionCtrl.text.trim().isEmpty
                            ? null
                            : descriptionCtrl.text.trim(),
                      );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                } catch (error) {
                  setSheetState(() => busy = false);
                  if (context.mounted) showAgriError(context, error);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}
