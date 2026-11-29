class DashboardActivity {
  final String kind;
  final DateTime createdAt;

  const DashboardActivity({required this.kind, required this.createdAt});

  factory DashboardActivity.fromJson(Map<String, dynamic> json) =>
      DashboardActivity(
        kind: json['kind'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class DashboardSummary {
  final int farms;
  final int farmsThisMonth;
  final int consultations;
  final int consultationsThisMonth;
  final int plants;
  final int aiConversations;
  final int aiConversationsThisMonth;
  final List<DashboardActivity> activities;

  const DashboardSummary({
    required this.farms,
    required this.farmsThisMonth,
    required this.consultations,
    required this.consultationsThisMonth,
    required this.plants,
    required this.aiConversations,
    required this.aiConversationsThisMonth,
    required this.activities,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        farms: json['farms'] as int,
        farmsThisMonth: json['farms_this_month'] as int,
        consultations: json['consultations'] as int,
        consultationsThisMonth: json['consultations_this_month'] as int,
        plants: json['plants'] as int,
        aiConversations: json['ai_conversations'] as int,
        aiConversationsThisMonth: json['ai_conversations_this_month'] as int,
        activities: (json['activities'] as List)
            .map((item) => DashboardActivity.fromJson(
                (item as Map).cast<String, dynamic>()))
            .toList(),
      );
}
