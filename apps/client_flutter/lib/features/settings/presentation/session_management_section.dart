import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../auth/data/session_dto.dart';
import '../../auth/providers/auth_repository_provider.dart';
import '../providers/session_management_provider.dart';

class SessionManagementSection extends ConsumerWidget {
  const SessionManagementSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final sessionData = ref.watch(sessionManagementProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profileSessionsTitle,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AfColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        sessionData.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                error is ApiException
                    ? error.message
                    : l10n.profileSessionsLoadError,
                style: const TextStyle(color: AfColors.textSecondary),
              ),
              TextButton(
                onPressed: () => ref.invalidate(sessionManagementProvider),
                child: Text(l10n.healthRetry),
              ),
            ],
          ),
          data: (data) => _buildSessions(context, ref, l10n, data),
        ),
      ],
    );
  }

  Widget _buildSessions(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    SessionManagementData data,
  ) {
    if (data.currentSessionId == null) {
      return Text(
        l10n.profileSessionsCurrentUnknown,
        style: const TextStyle(color: AfColors.textSecondary, height: 1.5),
      );
    }

    final activeSessions = data.sessions
        .where((session) => session.isActiveAt(DateTime.now()))
        .toList(growable: false);
    if (activeSessions.isEmpty) {
      return Text(
        l10n.profileSessionsEmpty,
        style: const TextStyle(color: AfColors.textSecondary),
      );
    }

    return Column(
      children: [
        for (final session in activeSessions)
          _sessionTile(context, ref, l10n, session, data.currentSessionId!),
      ],
    );
  }

  Widget _sessionTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    UserSession session,
    String currentSessionId,
  ) {
    final isCurrent = session.id == currentSessionId;
    final deviceInfo = session.deviceInfo?.trim();
    final title = isCurrent
        ? l10n.profileSessionThisDevice
        : (deviceInfo == null || deviceInfo.isEmpty
              ? l10n.profileSessionUnknownDevice
              : deviceInfo);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          isCurrent ? Icons.phone_iphone : Icons.devices_other_outlined,
          color: AfColors.brandPrimary,
        ),
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${l10n.profileSessionCreatedAt(formatDate(session.createdAt.toLocal()))}\n'
          '${l10n.profileSessionExpiresAt(formatDate(session.expiresAt.toLocal()))}',
        ),
        isThreeLine: true,
        trailing: isCurrent
            ? null
            : TextButton(
                onPressed: () => _confirmAndRevoke(context, ref, l10n, session),
                child: Text(l10n.profileSessionRevoke),
              ),
      ),
    );
  }

  Future<void> _confirmAndRevoke(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    UserSession session,
  ) async {
    final confirmed = await AfConfirmDialog.show(
      context,
      title: l10n.profileSessionRevokeTitle,
      body: l10n.profileSessionRevokeBody,
      confirmLabel: l10n.profileSessionRevoke,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(authRepositoryProvider).revokeSession(session.id);
      ref.invalidate(sessionManagementProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSessionRevoked)));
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
