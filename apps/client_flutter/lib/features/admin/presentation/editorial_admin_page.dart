import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../auth/providers/auth_controller.dart';
import '../data/editorial_dto.dart';
import '../providers/editorial_providers.dart';
import 'editorial_form_page.dart';

class EditorialAdminPage extends ConsumerStatefulWidget {
  const EditorialAdminPage({super.key});

  @override
  ConsumerState<EditorialAdminPage> createState() => _EditorialAdminPageState();
}

class _EditorialAdminPageState extends ConsumerState<EditorialAdminPage> {
  EditorialDomain _domain = EditorialDomain.health;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final workspace = ref.watch(editorialWorkspaceProvider);
    final roles = ref.watch(authControllerProvider).value?.roles ?? const [];

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(
        title: Text(l10n.editorialTitle),
        backgroundColor: AfColors.surface,
        foregroundColor: AfColors.textPrimary,
      ),
      body: workspace.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AfColors.brandPrimary),
        ),
        error: (error, _) => _loadError(context, ref, l10n, error),
        data: (data) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.editorialHealth),
                    selected: _domain == EditorialDomain.health,
                    onSelected: (_) =>
                        setState(() => _domain = EditorialDomain.health),
                  ),
                  ChoiceChip(
                    label: Text(l10n.editorialBotany),
                    selected: _domain == EditorialDomain.botany,
                    onSelected: (_) =>
                        setState(() => _domain = EditorialDomain.botany),
                  ),
                ],
              ),
            ),
            Expanded(child: _recordList(context, ref, l10n, data, roles)),
          ],
        ),
      ),
      floatingActionButton: workspace.whenOrNull(
        data: (data) => FloatingActionButton.extended(
          onPressed: () => _openForm(data),
          icon: const Icon(Icons.add),
          label: Text(
            _domain == EditorialDomain.health
                ? l10n.editorialNewDisease
                : l10n.editorialNewPlant,
          ),
        ),
      ),
    );
  }

  Widget _loadError(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Object error,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error is ApiException ? error.message : l10n.editorialLoadError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AfColors.textSecondary),
            ),
            TextButton(
              onPressed: () => ref.invalidate(editorialWorkspaceProvider),
              child: Text(l10n.healthRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recordList(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    EditorialWorkspace workspace,
    List<String> roles,
  ) {
    final List<EditorialRecord> records = _domain == EditorialDomain.health
        ? workspace.healthDiseases
        : workspace.plants;
    if (records.isEmpty) {
      return Center(
        child: Text(
          _domain == EditorialDomain.health
              ? l10n.editorialEmptyHealth
              : l10n.editorialEmptyBotany,
          style: const TextStyle(color: AfColors.textSecondary),
        ),
      );
    }

    final categories = _domain == EditorialDomain.health
        ? workspace.healthCategories
        : workspace.plantCategories;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final record = records[index];
        final categoryLabel = categories
            .where((category) => category.code == record.category)
            .map((category) => category.label)
            .firstOrNull;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    record.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${categoryLabel ?? record.category} • '
                      '${l10n.editorialUpdatedAt(formatDate(record.updatedAt.toLocal()))}',
                    ),
                  ),
                  trailing: Chip(
                    label: Text(_statusLabel(l10n, record.status)),
                  ),
                ),
                if (record.sourceIds.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.editorialNoSourcesAttached,
                      style: const TextStyle(color: AfColors.accentWarning),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (record.status != 'archive')
                      TextButton.icon(
                        onPressed: () => _openForm(workspace, record: record),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editorialEdit),
                      ),
                    for (final action in _availableActions(
                      record.status,
                      roles,
                    ))
                      TextButton(
                        onPressed: () => _confirmTransition(
                          context,
                          ref,
                          l10n,
                          record,
                          action,
                        ),
                        child: Text(_actionLabel(l10n, action)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<String> _availableActions(String status, List<String> roles) {
    final actions = <String>[];
    final isAdmin = roles.contains('admin');
    final canSubmit = roles.any(
      (role) => const ['contributor', 'expert', 'admin'].contains(role),
    );
    final canValidate = roles.any(
      (role) => const ['expert', 'admin'].contains(role),
    );

    if (status == 'brouillon' && canSubmit) actions.add('submit');
    if (status == 'en_revision' && canValidate) actions.add('validate');
    if (status == 'valide' && isAdmin) actions.add('publish');
    if (status == 'publie' && isAdmin) actions.add('suspend');
    if (status == 'suspendu' && isAdmin) actions.add('publish');
    if (status != 'archive' && isAdmin) actions.add('archive');
    return actions;
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'brouillon' => l10n.editorialStatusDraft,
    'en_revision' => l10n.editorialStatusReview,
    'valide' => l10n.editorialStatusValidated,
    'publie' => l10n.editorialStatusPublished,
    'suspendu' => l10n.editorialStatusSuspended,
    'archive' => l10n.editorialStatusArchived,
    _ => status,
  };

  String _actionLabel(AppLocalizations l10n, String action) => switch (action) {
    'submit' => l10n.editorialSubmit,
    'validate' => l10n.editorialValidate,
    'publish' => l10n.editorialPublish,
    'suspend' => l10n.editorialSuspend,
    'archive' => l10n.editorialArchive,
    _ => action,
  };

  Future<void> _openForm(
    EditorialWorkspace workspace, {
    EditorialRecord? record,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditorialFormPage(
          domain: _domain,
          workspace: workspace,
          record: record,
        ),
      ),
    );
    if (mounted) ref.invalidate(editorialWorkspaceProvider);
  }

  Future<void> _confirmTransition(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    EditorialRecord record,
    String action,
  ) async {
    final label = _actionLabel(l10n, action);
    final confirmed = await AfConfirmDialog.show(
      context,
      title: l10n.editorialConfirmTitle,
      body: l10n.editorialConfirmAction(label),
      confirmLabel: label,
      cancelLabel: l10n.cancel,
      danger: action == 'archive' || action == 'suspend',
    );
    if (!confirmed || !context.mounted) return;

    try {
      final repository = ref.read(editorialRepositoryProvider);
      if (record is HealthEditorialRecord) {
        await repository.transitionDisease(id: record.id, action: action);
      } else if (record is BotanyEditorialRecord) {
        await repository.transitionPlant(id: record.id, action: action);
      }
      ref.invalidate(editorialWorkspaceProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.editorialActionCompleted)));
      }
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}
