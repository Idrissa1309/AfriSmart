import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/af_button.dart';
import '../data/editorial_dto.dart';
import '../providers/editorial_providers.dart';

class EditorialFormPage extends ConsumerStatefulWidget {
  final EditorialDomain domain;
  final EditorialWorkspace workspace;
  final EditorialRecord? record;

  const EditorialFormPage({
    super.key,
    required this.domain,
    required this.workspace,
    this.record,
  });

  @override
  ConsumerState<EditorialFormPage> createState() => _EditorialFormPageState();
}

class _EditorialFormPageState extends ConsumerState<EditorialFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _scientificName = TextEditingController();
  final _commonName = TextEditingController();
  final _family = TextEditingController();
  final _nameWolof = TextEditingController();
  final _namePulaar = TextEditingController();
  final _region = TextEditingController();
  final _description = TextEditingController();
  final _habitat = TextEditingController();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _symptoms = TextEditingController();
  final _warningSigns = TextEditingController();
  final _prevention = TextEditingController();
  final _nutrition = TextEditingController();
  final _traditionalUsages = TextEditingController();
  final _precautions = TextEditingController();
  final Set<String> _selectedSourceIds = {};
  final List<EditorialSource> _sources = [];
  final List<_BenefitFields> _benefits = [];
  final List<_PreparationFields> _preparations = [];
  late final List<EditorialCategory> _categories;
  String? _category;
  DateTime? _nextRevisionDate;
  bool _safetyEstablished = false;
  bool _saving = false;

  bool get _isHealth => widget.domain == EditorialDomain.health;

  @override
  void initState() {
    super.initState();
    _categories = _isHealth
        ? widget.workspace.healthCategories
        : widget.workspace.plantCategories;
    _sources.addAll(widget.workspace.sources);
    final record = widget.record;
    _category = record?.category ?? _categories.firstOrNull?.code;
    if (record != null) {
      _selectedSourceIds.addAll(record.sourceIds);
      _nextRevisionDate = record.nextRevisionDate;
    }

    if (record is HealthEditorialRecord) {
      _title.text = record.title;
      _summary.text = record.summary;
      _symptoms.text = record.symptoms.join('\n');
      _warningSigns.text = record.warningSigns.join('\n');
      _prevention.text = record.prevention.join('\n');
      _nutrition.text = record.nutrition ?? '';
    } else if (record is BotanyEditorialRecord) {
      _scientificName.text = record.scientificName;
      _commonName.text = record.commonName ?? '';
      _family.text = record.family ?? '';
      _nameWolof.text = record.nameWolof ?? '';
      _namePulaar.text = record.namePulaar ?? '';
      _region.text = record.region ?? '';
      _description.text = record.description;
      _habitat.text = record.habitat ?? '';
      _traditionalUsages.text = record.traditionalUsages.join('\n');
      _precautions.text = record.precautions.join('\n');
      _safetyEstablished = record.safetyEstablished;
      _benefits.addAll(
        record.benefits.map(
          (benefit) =>
              _BenefitFields(label: benefit.label, level: benefit.level),
        ),
      );
      _preparations.addAll(
        record.preparations.map(
          (preparation) => _PreparationFields(
            name: preparation.name,
            kind: preparation.kind,
            ingredients: preparation.ingredients.join('\n'),
            steps: preparation.steps.join('\n'),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _allControllers) {
      controller.dispose();
    }
    for (final benefit in _benefits) {
      benefit.dispose();
    }
    for (final preparation in _preparations) {
      preparation.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _allControllers => [
    _scientificName,
    _commonName,
    _family,
    _nameWolof,
    _namePulaar,
    _region,
    _description,
    _habitat,
    _title,
    _summary,
    _symptoms,
    _warningSigns,
    _prevention,
    _nutrition,
    _traditionalUsages,
    _precautions,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(
        title: Text(
          widget.record == null
              ? (_isHealth ? l10n.editorialNewDisease : l10n.editorialNewPlant)
              : l10n.editorialEditRecord,
        ),
        backgroundColor: AfColors.surface,
        foregroundColor: AfColors.textPrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isHealth)
                    ..._healthFields(l10n)
                  else
                    ..._plantFields(l10n),
                  const SizedBox(height: 20),
                  _buildSourcePicker(l10n),
                  const SizedBox(height: 20),
                  _buildReviewDatePicker(context, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AfButton(
          label: widget.record == null
              ? l10n.editorialCreate
              : l10n.editorialSave,
          loading: _saving,
          onPressed: _saving ? null : () => _save(l10n),
        ),
      ),
    );
  }

  List<Widget> _healthFields(AppLocalizations l10n) => [
    _textField(
      controller: _title,
      label: l10n.editorialDiseaseTitle,
      required: true,
    ),
    const SizedBox(height: 14),
    _categoryPicker(l10n),
    const SizedBox(height: 14),
    _textField(
      controller: _summary,
      label: l10n.editorialSummary,
      required: true,
      minLength: 10,
      maxLines: 4,
    ),
    const SizedBox(height: 14),
    _textField(
      controller: _symptoms,
      label: l10n.editorialSymptomsLines,
      maxLines: 4,
    ),
    const SizedBox(height: 14),
    _textField(
      controller: _warningSigns,
      label: l10n.editorialWarningSignsLines,
      maxLines: 4,
    ),
    const SizedBox(height: 14),
    _textField(
      controller: _prevention,
      label: l10n.editorialPreventionLines,
      maxLines: 4,
    ),
    const SizedBox(height: 14),
    _textField(
      controller: _nutrition,
      label: l10n.editorialNutrition,
      maxLines: 3,
    ),
  ];

  List<Widget> _plantFields(AppLocalizations l10n) => [
    _textField(
      controller: _scientificName,
      label: l10n.editorialScientificName,
      required: true,
    ),
    const SizedBox(height: 14),
    _textField(controller: _commonName, label: l10n.editorialCommonName),
    const SizedBox(height: 14),
    _textField(controller: _family, label: l10n.editorialFamily),
    const SizedBox(height: 14),
    _textField(controller: _nameWolof, label: l10n.editorialNameWolof),
    const SizedBox(height: 14),
    _textField(controller: _namePulaar, label: l10n.editorialNamePulaar),
    const SizedBox(height: 14),
    _categoryPicker(l10n),
    const SizedBox(height: 14),
    _textField(controller: _region, label: l10n.editorialRegion),
    const SizedBox(height: 14),
    _textField(
      controller: _description,
      label: l10n.editorialDescription,
      required: true,
      minLength: 10,
      maxLines: 5,
    ),
    const SizedBox(height: 14),
    _textField(controller: _habitat, label: l10n.editorialHabitat, maxLines: 3),
    const SizedBox(height: 14),
    _textField(
      controller: _traditionalUsages,
      label: l10n.editorialTraditionalUsagesLines,
      maxLines: 4,
    ),
    const SizedBox(height: 14),
    _textField(
      controller: _precautions,
      label: l10n.editorialPrecautionsLines,
      maxLines: 4,
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.editorialSafetyEstablished),
      value: _safetyEstablished,
      onChanged: (value) => setState(() => _safetyEstablished = value),
    ),
    _buildBenefits(l10n),
    const SizedBox(height: 14),
    _buildPreparations(l10n),
  ];

  Widget _categoryPicker(AppLocalizations l10n) =>
      DropdownButtonFormField<String>(
        initialValue: _categories.any((item) => item.code == _category)
            ? _category
            : null,
        decoration: InputDecoration(
          labelText: l10n.editorialCategory,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final category in _categories)
            DropdownMenuItem(value: category.code, child: Text(category.label)),
        ],
        validator: (value) => value == null ? l10n.editorialRequired : null,
        onChanged: (value) => setState(() => _category = value),
      );

  Widget _textField({
    required TextEditingController controller,
    required String label,
    bool required = false,
    int minLength = 1,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      minLines: maxLines == 1 ? 1 : null,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final content = value?.trim() ?? '';
        if (required && content.isEmpty) {
          return AppLocalizations.of(context)!.editorialRequired;
        }
        if (required && content.length < minLength) {
          return AppLocalizations.of(context)!.editorialTooShort;
        }
        return null;
      },
    );
  }

  Widget _buildSourcePicker(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.editorialSources,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AfColors.textPrimary,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.editorialSourcesHint,
        style: const TextStyle(color: AfColors.textSecondary),
      ),
      const SizedBox(height: 8),
      if (_sources.isEmpty)
        Text(
          l10n.editorialNoSources,
          style: const TextStyle(color: AfColors.textSecondary),
        )
      else
        ..._sources.map(
          (source) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _selectedSourceIds.contains(source.id),
            title: Text(source.title),
            subtitle: Text(source.publisher),
            onChanged: (selected) => setState(() {
              if (selected == true) {
                _selectedSourceIds.add(source.id);
              } else {
                _selectedSourceIds.remove(source.id);
              }
            }),
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _saving ? null : () => _addSource(l10n),
          icon: const Icon(Icons.add),
          label: Text(l10n.editorialAddSource),
        ),
      ),
    ],
  );

  Widget _buildReviewDatePicker(BuildContext context, AppLocalizations l10n) {
    final selectedDate = _nextRevisionDate;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _saving
                ? null
                : () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() => _nextRevisionDate = date);
                    }
                  },
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              selectedDate == null
                  ? l10n.editorialChooseReviewDate
                  : l10n.editorialReviewDate(
                      '${selectedDate.day.toString().padLeft(2, '0')}/'
                      '${selectedDate.month.toString().padLeft(2, '0')}/'
                      '${selectedDate.year}',
                    ),
            ),
          ),
        ),
        if (selectedDate != null)
          IconButton(
            tooltip: l10n.editorialClearReviewDate,
            onPressed: _saving
                ? null
                : () => setState(() => _nextRevisionDate = null),
            icon: const Icon(Icons.clear),
          ),
      ],
    );
  }

  Widget _buildBenefits(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.editorialBenefits,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      for (var index = 0; index < _benefits.length; index++)
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _benefits[index].label,
                decoration: InputDecoration(
                  labelText: l10n.editorialBenefitLabel,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _benefits[index].level,
                decoration: InputDecoration(
                  labelText: l10n.editorialEvidenceLevel,
                ),
                items: [
                  for (final level in _evidenceLevels)
                    DropdownMenuItem(
                      value: level,
                      child: Text(_evidenceLabel(l10n, level)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _benefits[index].level = value);
                  }
                },
              ),
            ),
            IconButton(
              tooltip: l10n.editorialRemove,
              onPressed: () => setState(() {
                _benefits.removeAt(index).dispose();
              }),
              icon: const Icon(Icons.remove_circle_outline),
            ),
          ],
        ),
      TextButton.icon(
        onPressed: () => setState(() => _benefits.add(_BenefitFields())),
        icon: const Icon(Icons.add),
        label: Text(l10n.editorialAddBenefit),
      ),
    ],
  );

  Widget _buildPreparations(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.editorialPreparations,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      for (var index = 0; index < _preparations.length; index++)
        Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _preparations[index].name,
                        decoration: InputDecoration(
                          labelText: l10n.editorialPreparationName,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.editorialRemove,
                      onPressed: () => setState(() {
                        _preparations.removeAt(index).dispose();
                      }),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
                DropdownButtonFormField<String>(
                  initialValue: _preparations[index].kind,
                  decoration: InputDecoration(
                    labelText: l10n.editorialPreparationKind,
                  ),
                  items: [
                    for (final kind in _preparationKinds)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(_preparationLabel(l10n, kind)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _preparations[index].kind = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _preparations[index].ingredients,
                  decoration: InputDecoration(
                    labelText: l10n.editorialIngredientsLines,
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _preparations[index].steps,
                  decoration: InputDecoration(
                    labelText: l10n.editorialStepsLines,
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
        ),
      TextButton.icon(
        onPressed: () =>
            setState(() => _preparations.add(_PreparationFields())),
        icon: const Icon(Icons.add),
        label: Text(l10n.editorialAddPreparation),
      ),
    ],
  );

  static const _evidenceLevels = [
    'alimentaire',
    'traditionnelle',
    'etudes_scientifiques',
    'preuve_clinique',
  ];
  static const _preparationKinds = [
    'boisson',
    'jus',
    'infusion',
    'sirop',
    'plat',
    'autre',
  ];

  String _evidenceLabel(AppLocalizations l10n, String level) => switch (level) {
    'alimentaire' => l10n.editorialEvidenceFood,
    'traditionnelle' => l10n.editorialEvidenceTraditional,
    'etudes_scientifiques' => l10n.editorialEvidenceStudies,
    'preuve_clinique' => l10n.editorialEvidenceClinical,
    _ => level,
  };

  String _preparationLabel(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'boisson' => l10n.editorialPreparationDrink,
        'jus' => l10n.editorialPreparationJuice,
        'infusion' => l10n.editorialPreparationInfusion,
        'sirop' => l10n.editorialPreparationSyrup,
        'plat' => l10n.editorialPreparationDish,
        _ => l10n.editorialPreparationOther,
      };

  Future<void> _addSource(AppLocalizations l10n) async {
    final draft = await showDialog<_SourceDraft>(
      context: context,
      builder: (context) => _NewSourceDialog(l10n: l10n),
    );
    if (draft == null || !mounted) return;

    try {
      final source = await ref
          .read(editorialRepositoryProvider)
          .createSource(
            title: draft.title,
            publisher: draft.publisher,
            url: draft.url,
            kind: draft.kind,
          );
      setState(() {
        _sources.add(source);
        _selectedSourceIds.add(source.id);
      });
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) return;
    setState(() => _saving = true);

    try {
      final repository = ref.read(editorialRepositoryProvider);
      final sourceIds = _selectedSourceIds.toList(growable: false);
      final nextRevisionDate = _nextRevisionDate == null
          ? null
          : '${_nextRevisionDate!.year.toString().padLeft(4, '0')}-'
                '${_nextRevisionDate!.month.toString().padLeft(2, '0')}-'
                '${_nextRevisionDate!.day.toString().padLeft(2, '0')}';

      if (_isHealth) {
        final data = {
          'title': _title.text.trim(),
          'category': _category,
          'summary': _summary.text.trim(),
          'symptoms': _lines(_symptoms.text),
          'warning_signs': _lines(_warningSigns.text),
          'prevention': _lines(_prevention.text),
          'nutrition': _optionalText(_nutrition.text),
          'source_ids': sourceIds,
          'next_revision_date': nextRevisionDate,
        };
        final record = widget.record;
        if (record is HealthEditorialRecord) {
          await repository.updateDisease(id: record.id, data: data);
        } else {
          await repository.createDisease(data);
        }
      } else {
        final data = {
          'scientific_name': _scientificName.text.trim(),
          'common_name': _optionalText(_commonName.text),
          'family': _optionalText(_family.text),
          'name_wolof': _optionalText(_nameWolof.text),
          'name_pulaar': _optionalText(_namePulaar.text),
          'category': _category,
          'region': _optionalText(_region.text),
          'description': _description.text.trim(),
          'habitat': _optionalText(_habitat.text),
          'benefits': [
            for (final item in _benefits)
              if (item.label.text.trim().isNotEmpty)
                {'label': item.label.text.trim(), 'level': item.level},
          ],
          'traditional_usages': _lines(_traditionalUsages.text),
          'precautions': _lines(_precautions.text),
          'safety_established': _safetyEstablished,
          'preparations': [
            for (final item in _preparations)
              if (item.name.text.trim().isNotEmpty)
                {
                  'name': item.name.text.trim(),
                  'kind': item.kind,
                  'ingredients': _lines(item.ingredients.text),
                  'steps': _lines(item.steps.text),
                },
          ],
          'source_ids': sourceIds,
          'next_revision_date': nextRevisionDate,
        };
        final record = widget.record;
        if (record is BotanyEditorialRecord) {
          await repository.updatePlant(id: record.id, data: data);
        } else {
          await repository.createPlant(data);
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.editorialSaved)));
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<String> _lines(String value) => value
      .split('\n')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  String? _optionalText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}

class _BenefitFields {
  final TextEditingController label;
  String level;

  _BenefitFields({String label = '', this.level = 'alimentaire'})
    : label = TextEditingController(text: label);

  void dispose() => label.dispose();
}

class _PreparationFields {
  final TextEditingController name;
  final TextEditingController ingredients;
  final TextEditingController steps;
  String kind;

  _PreparationFields({
    String name = '',
    this.kind = 'autre',
    String ingredients = '',
    String steps = '',
  }) : name = TextEditingController(text: name),
       ingredients = TextEditingController(text: ingredients),
       steps = TextEditingController(text: steps);

  void dispose() {
    name.dispose();
    ingredients.dispose();
    steps.dispose();
  }
}

class _SourceDraft {
  final String title;
  final String publisher;
  final String? url;
  final String kind;

  const _SourceDraft({
    required this.title,
    required this.publisher,
    required this.url,
    required this.kind,
  });
}

class _NewSourceDialog extends StatefulWidget {
  final AppLocalizations l10n;

  const _NewSourceDialog({required this.l10n});

  @override
  State<_NewSourceDialog> createState() => _NewSourceDialogState();
}

class _NewSourceDialogState extends State<_NewSourceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _publisher = TextEditingController();
  final _url = TextEditingController();
  String _kind = 'institution';

  @override
  void dispose() {
    _title.dispose();
    _publisher.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.editorialAddSource),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_title, l10n.editorialSourceTitle, minLength: 3),
              const SizedBox(height: 12),
              _field(_publisher, l10n.editorialSourcePublisher, minLength: 2),
              const SizedBox(height: 12),
              TextFormField(
                controller: _url,
                decoration: InputDecoration(
                  labelText: l10n.editorialSourceUrl,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final url = value?.trim() ?? '';
                  if (url.isEmpty) return null;
                  final parsed = Uri.tryParse(url);
                  return parsed != null &&
                          parsed.hasScheme &&
                          parsed.host.isNotEmpty &&
                          const [
                            'http',
                            'https',
                          ].contains(parsed.scheme.toLowerCase())
                      ? null
                      : l10n.editorialInvalidUrl;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _kind,
                decoration: InputDecoration(
                  labelText: l10n.editorialSourceKind,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final kind in const [
                    'institution',
                    'guide',
                    'article',
                    'autre',
                  ])
                    DropdownMenuItem(value: kind, child: Text(kind)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _kind = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              _SourceDraft(
                title: _title.text.trim(),
                publisher: _publisher.text.trim(),
                url: _url.text.trim().isEmpty ? null : _url.text.trim(),
                kind: _kind,
              ),
            );
          },
          child: Text(l10n.editorialCreate),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required int minLength,
  }) => TextFormField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return widget.l10n.editorialRequired;
      if (text.length < minLength) return widget.l10n.editorialTooShort;
      return null;
    },
  );
}
