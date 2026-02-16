// lib/core/models/monthly_growth.dart
class GrowthData {
  final int total;
  final int added;
  final int removed;
  final double percentage;

  GrowthData({
    required this.total,
    required this.added,
    required this.removed,
    required this.percentage,
  });

  factory GrowthData.fromJson(Map<String, dynamic> json) {
    return GrowthData(
      total: json['total'] ?? 0,
      added: json['added'] ?? 0,
      removed: json['removed'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'added': added,
      'removed': removed,
      'percentage': percentage,
    };
  }
}

class MonthlyGrowth {
  final String month; // Format: YYYY-MM
  final int year;
  final int monthNumber;
  final GrowthData users;
  final GrowthData properties;
  final GrowthData contracts;
  final GrowthData transactions;

  MonthlyGrowth({
    required this.month,
    required this.year,
    required this.monthNumber,
    required this.users,
    required this.properties,
    required this.contracts,
    required this.transactions,
  });

  factory MonthlyGrowth.fromJson(Map<String, dynamic> json) {
    return MonthlyGrowth(
      month: json['month'] ?? '',
      year: json['year'] ?? DateTime.now().year,
      monthNumber: json['month_number'] ?? DateTime.now().month,
      users: GrowthData.fromJson(json['users'] ?? {}),
      properties: GrowthData.fromJson(json['properties'] ?? {}),
      contracts: GrowthData.fromJson(json['contracts'] ?? {}),
      transactions: GrowthData.fromJson(json['transactions'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'year': year,
      'month_number': monthNumber,
      'users': users.toJson(),
      'properties': properties.toJson(),
      'contracts': contracts.toJson(),
      'transactions': transactions.toJson(),
    };
  }
}
