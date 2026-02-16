// lib/core/models/admin_report.dart
import 'monthly_growth.dart';
import 'recent_activity.dart';

class AdminReport {
  final int id;
  final String title;
  final String type; // 'monthly', 'quarterly', 'annual', 'custom'
  final DateTime startDate;
  final DateTime endDate;
  final Map<String, dynamic> summary;
  final List<MonthlyGrowth> growthData;
  final List<RecentActivity> activities;
  final DateTime generatedAt;
  final int generatedBy;

  AdminReport({
    required this.id,
    required this.title,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.summary,
    required this.growthData,
    required this.activities,
    required this.generatedAt,
    required this.generatedBy,
  });

  factory AdminReport.fromJson(Map<String, dynamic> json) {
    return AdminReport(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      type: json['type'] ?? 'monthly',
      startDate: DateTime.parse(json['start_date'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['end_date'] ?? DateTime.now().toIso8601String()),
      summary: json['summary'] ?? {},
      growthData: (json['growth_data'] as List<dynamic>?)
          ?.map((item) => MonthlyGrowth.fromJson(item))
          .toList() ?? [],
      activities: (json['activities'] as List<dynamic>?)
          ?.map((item) => RecentActivity.fromJson(item))
          .toList() ?? [],
      generatedAt: DateTime.parse(json['generated_at'] ?? DateTime.now().toIso8601String()),
      generatedBy: json['generated_by'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'summary': summary,
      'growth_data': growthData.map((item) => item.toJson()).toList(),
      'activities': activities.map((item) => item.toJson()).toList(),
      'generated_at': generatedAt.toIso8601String(),
      'generated_by': generatedBy,
    };
  }
}
