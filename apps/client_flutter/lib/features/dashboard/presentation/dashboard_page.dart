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

  const _ActivityEntry({
    required this.date,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
  });
}

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  bool _showAllActivities = false;

  @override
  Widget build(BuildContext context) {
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

    final now = DateTime.now();
    final farmsDelta =
        farms.where((farm) => _sameMonth(farm.createdAt, now)).length;
    final consultationsDelta =
        notes.where((note) => _sameMonth(_parse(note.recordedAt, now), now)).length;
    final aiDelta = conversations
        .where((conversation) =>
            _sameMonth(_parse(conversation.updatedAt, now), now))
        .length;

    final activities = _collectActivities(
      l10n: l10n,
      conversations: conversations,
      notes: notes,
      farms: farms,
    );
    final visibleActivities = _showAllActivities
        ? activities
        : activities.take(5).toList();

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
                            fontSize: 26,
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
                          formatDate(now),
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
                    mainAxisExtent: 172,
                    childAspectRatio: 1,
                    children: [
                      _kpiCard(
                        icon: Icons.eco_outlined,
                        iconColor: AfColors.brandPrimary,
                        background: AfColors.brandPrimarySoft,
                        label: l10n.kpiFarms,
                        value: '${overview.value?.farms ?? farms.length}',
                        delta: farmsDelta > 0
                            ? l10n.kpiMonthlyDelta(farmsDelta)
                            : null,
                        deltaColor: AfColors.brandPrimary,
                      ),
                      _kpiCard(
                        icon: Icons.monitor_heart_outlined,
                        iconColor: AfColors.accentHealth,
                        background: AfColors.accentHealthSoft,
                        label: l10n.kpiConsultations,
                        value: '${notes.length + measurements.length}',
                        delta: consultationsDelta > 0
                            ? l10n.kpiMonthlyDelta(consultationsDelta)
                            : null,
                        deltaColor: AfColors.accentHealth,
                      ),
                      _kpiCard(
                        icon: Icons.local_florist_outlined,
                        iconColor: AfColors.accentBotany,
                        background: AfColors.accentBotanySoft,
                        label: l10n.kpiPlantes,
                        value: '${plants?.length ?? 0}',
                        delta: null,
                        deltaColor: AfColors.accentBotany,
                      ),
                      _kpiCard(
                        icon: Icons.chat_bubble_outlined,
                        iconColor: AfColors.accentAi,
                        background: AfColors.accentAiSoft,
                        label: l10n.kpiQuestionsAi,
                        value: '${conversations.length}',
                        delta: aiDelta > 0 ? l10n.kpiMonthlyDelta(aiDelta) : null,
                        deltaColor: AfColors.accentAi,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 800;
                  final activityCard = _activityCard(l10n, visibleActivities);
                  final tipCard = _tipCard(l10n);
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: activityCard),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: tipCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      activityCard,
                      const SizedBox(height: 16),
                      tipCard,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activityCard(AppLocalizations l10n, List<_ActivityEntry> entries) {
    return AfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recentActivity,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            SizedBox(
              height: 160,
              child: AfEmptyState(
                icon: Icons.hourglass_empty,
                message: l10n.noRecentActivity,
              ),
            )
          else
            for (final entry in entries) ...[
              _ActivityTile(entry: entry, timeLabel: _timeAgo(l10n, entry.date)),
              if (entry != entries.last) const Divider(height: 12),
            ],
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() =>
                    _showAllActivities = !_showAllActivities),
                child: Text(
                  _showAllActivities ? l10n.viewLess : l10n.viewAll,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AfColors.brandPrimary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tipCard(AppLocalizations l10n) {
    return AfCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AfRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb,
                    color: AfColors.accentWarning,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.tipOfDay,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                l10n.tipOfDayText,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
            Image.asset(
              'assets/images/seedlings.jpg',
              width: double.infinity,
              height: 150,
              fit: BoxFit.cover,
            ),
          ],
        ),
      ),
    );
  }

  bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  DateTime _parse(String value, DateTime fallback) =>
      DateTime.tryParse(value) ?? fallback;

  List<_ActivityEntry> _collectActivities({
    required AppLocalizations l10n,
    required List<ConversationDto> conversations,
    required List<PersonalNote> notes,
    required List<Farm> farms,
  }) {
    final entries = <_ActivityEntry>[
      for (final conversation in conversations)
        _ActivityEntry(
          date: DateTime.tryParse(conversation.updatedAt) ?? DateTime.now(),
          icon: Icons.chat_bubble_outlined,
          iconColor: AfColors.accentAi,
          iconBackground: AfColors.accentAiSoft,
          label: l10n.activityAiQuestion,
        ),
      for (final note in notes)
        _ActivityEntry(
          date: DateTime.tryParse(note.recordedAt) ?? DateTime.now(),
          icon: Icons.monitor_heart_outlined,
          iconColor: AfColors.accentHealth,
          iconBackground: AfColors.accentHealthSoft,
          label: l10n.activityHealthNote,
        ),
      for (final farm in farms)
        _ActivityEntry(
          date: farm.createdAt,
          icon: Icons.eco_outlined,
          iconColor: AfColors.brandPrimary,
          iconBackground: AfColors.brandPrimarySoft,
          label: l10n.activityFarmAdded,
        ),
    ];
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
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
    required Color background,
    required String label,
    required String value,
    required String? delta,
    required Color deltaColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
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
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AfColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Center(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AfColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: SizedBox(
              height: 18,
              child: delta == null
                  ? null
                  : Text(
                      delta,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: deltaColor,
                      ),
                    ),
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
              shape: BoxShape.circle,
            ),
            child: Icon(entry.icon, color: entry.iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AfColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
