import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../agriculture/data/agri_dto.dart';
import '../../agriculture/providers/agri_providers.dart';
import '../../ai_assistant/data/ai_dto.dart';
import '../../ai_assistant/providers/ai_providers.dart';
import '../../auth/providers/auth_controller.dart';
import '../../botany/providers/botany_providers.dart';
import '../../health/data/health_dto.dart';
import '../../health/providers/health_providers.dart';

class _ActivityEntry {
  final DateTime date;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String detail;

  const _ActivityEntry({
    required this.date,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.detail,
  });
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).value;
    final name = user?.fullName ?? '';
    final firstName = name.split(' ').first;
    final overview = ref.watch(agricultureOverviewProvider);
    final farms = ref.watch(farmsProvider).value ?? const <Farm>[];
    final notes = ref.watch(personalNotesProvider).value ?? const <PersonalNote>[];
    final measurements =
        ref.watch(personalMeasurementsProvider).value ?? const <PersonalMeasurement>[];
    final conversations =
        ref.watch(conversationsProvider).value ?? const <ConversationDto>[];
    final plants = ref
        .watch(botanicalPlantsProvider((category: '', region: '', query: '')))
        .value;

    final activities = _collectActivities(
      l10n: l10n,
      conversations: conversations,
      notes: notes,
      farms: farms,
    );

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty
                              ? l10n.navDashboard
                              : l10n.dashboardGreeting(firstName),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.dashboardSubtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AfColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x0F000000),
                            blurRadius: 16,
                            offset: Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.dashboardToday,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AfColors.brandPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatDate(DateTime.now()),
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
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount =
                      constraints.maxWidth >= AfBreakpoints.desktop ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent: 160,
                    children: [
                      _kpiCard(
                        icon: Icons.agriculture_outlined,
                        iconColor: AfColors.brandPrimary,
                        iconBackground: AfColors.brandPrimarySoft,
                        label: l10n.kpiFarms,
                        value: '${overview.value?.farms ?? farms.length}',
                      ),
                      _kpiCard(
                        icon: Icons.monitor_heart_outlined,
                        iconColor: AfColors.accentHealth,
                        iconBackground: AfColors.accentHealthSoft,
                        label: l10n.kpiConsultations,
                        value: '${notes.length + measurements.length}',
                      ),
                      _kpiCard(
                        icon: Icons.local_florist_outlined,
                        iconColor: AfColors.accentBotany,
                        iconBackground: AfColors.accentBotanySoft,
                        label: l10n.kpiPlantes,
                        value: '${plants?.length ?? 0}',
                      ),
                      _kpiCard(
                        icon: Icons.smart_toy_outlined,
                        iconColor: AfColors.accentAi,
                        iconBackground: AfColors.accentAiSoft,
                        label: l10n.kpiQuestionsAi,
                        value: '${conversations.length}',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              AfCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AfColors.accentWarningSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline,
                        color: AfColors.accentWarning,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tipOfDay,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AfColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.tipOfDayText,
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
                ),
              ),
              const SizedBox(height: 24),
              AfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recentActivity,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AfColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (activities.isEmpty)
                      SizedBox(
                        height: 160,
                        child: AfEmptyState(
                          icon: Icons.hourglass_empty,
                          message: l10n.noRecentActivity,
                        ),
                      )
                    else
                      for (final entry in activities) ...[
                        _ActivityTile(entry: entry, timeLabel: _timeAgo(l10n, entry.date)),
                        if (entry != activities.last)
                          const Divider(height: 12),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_ActivityEntry> _collectActivities({
    required AppLocalizations l10n,
    required List<ConversationDto> conversations,
    required List<PersonalNote> notes,
    required List<Farm> farms,
  }) {
    final entries = <_ActivityEntry>[
      for (final conversation in conversations.take(3))
        _ActivityEntry(
          date: DateTime.tryParse(conversation.updatedAt) ??
              DateTime.now(),
          icon: Icons.smart_toy_outlined,
          iconColor: AfColors.accentAi,
          iconBackground: AfColors.accentAiSoft,
          label: l10n.activityAiQuestion,
          detail: conversation.title,
        ),
      for (final note in notes.take(3))
        _ActivityEntry(
          date: DateTime.tryParse(note.recordedAt) ?? DateTime.now(),
          icon: Icons.monitor_heart_outlined,
          iconColor: AfColors.accentHealth,
          iconBackground: AfColors.accentHealthSoft,
          label: l10n.activityHealthNote,
          detail: note.title ?? note.body,
        ),
      for (final farm in farms.take(3))
        _ActivityEntry(
          date: farm.createdAt,
          icon: Icons.agriculture_outlined,
          iconColor: AfColors.brandPrimary,
          iconBackground: AfColors.brandPrimarySoft,
          label: l10n.activityFarmAdded,
          detail: farm.name,
        ),
    ];
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries.take(5).toList();
  }

  String _timeAgo(AppLocalizations l10n, DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return l10n.timeNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
    return l10n.timeDaysAgo(diff.inDays);
  }

  Widget _kpiCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AfColors.surface,
        borderRadius: BorderRadius.circular(AfRadii.card),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AfColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final _ActivityEntry entry;
  final String timeLabel;

  const _ActivityTile({required this.entry, required this.timeLabel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: entry.iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(entry.icon, color: entry.iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                ),
                Text(
                  entry.detail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AfColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            timeLabel,
            style: const TextStyle(
              fontSize: 12,
              color: AfColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
