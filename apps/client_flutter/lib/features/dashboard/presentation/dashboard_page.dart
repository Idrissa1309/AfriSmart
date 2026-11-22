import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../agriculture/providers/agri_providers.dart';
import '../../auth/providers/auth_controller.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).value;
    final name = user?.fullName ?? '';
    final firstName = name.split(' ').first;
    final overview = ref.watch(agricultureOverviewProvider);
    final farmsCount = overview.value?.farms ?? 0;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? l10n.navDashboard : l10n.dashboardGreeting(firstName),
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
                        value: '$farmsCount',
                      ),
                      _kpiCard(
                        icon: Icons.favorite_outline,
                        iconColor: AfColors.accentHealth,
                        iconBackground: AfColors.accentHealthSoft,
                        label: l10n.kpiConsultations,
                        value: '0',
                      ),
                      _kpiCard(
                        icon: Icons.local_florist_outlined,
                        iconColor: AfColors.accentBotany,
                        iconBackground: AfColors.accentBotanySoft,
                        label: l10n.kpiPlantes,
                        value: '0',
                      ),
                      _kpiCard(
                        icon: Icons.smart_toy_outlined,
                        iconColor: AfColors.accentAi,
                        iconBackground: AfColors.accentAiSoft,
                        label: l10n.kpiQuestionsAi,
                        value: '0',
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
                    SizedBox(
                      height: 160,
                      child: AfEmptyState(
                        icon: Icons.hourglass_empty,
                        message: l10n.noRecentActivity,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
