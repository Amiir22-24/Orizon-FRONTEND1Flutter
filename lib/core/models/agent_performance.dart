/// Modèle pour les données de performance de l'agent
class AgentPerformance {
  final int totalProperties;
  final int validatedProperties;
  final int pendingProperties;
  final int rejectedProperties;
  final int totalViews;
  final double totalEarnings;
  final double pendingEarnings;
  final double paidEarnings;
  final double conversionRate;
  final double gainTrend;
  final List<MonthlyData> monthlyData;
  final List<TopProperty> topProperties;

  AgentPerformance({
    this.totalProperties = 0,
    this.validatedProperties = 0,
    this.pendingProperties = 0,
    this.rejectedProperties = 0,
    this.totalViews = 0,
    this.totalEarnings = 0,
    this.pendingEarnings = 0,
    this.paidEarnings = 0,
    this.conversionRate = 0,
    this.gainTrend = 0,
    this.monthlyData = const [],
    this.topProperties = const [],
  });

  factory AgentPerformance.fromJson(Map<String, dynamic> json) {
    return AgentPerformance(
      totalProperties: json['total_properties'] ?? 0,
      validatedProperties: json['validated_properties'] ?? 0,
      pendingProperties: json['pending_properties'] ?? 0,
      rejectedProperties: json['rejected_properties'] ?? 0,
      totalViews: json['total_views'] ?? 0,
      totalEarnings: _toDouble(json['total_earnings']),
      pendingEarnings: _toDouble(json['pending_earnings']),
      paidEarnings: _toDouble(json['paid_earnings']),
      conversionRate: _toDouble(json['conversion_rate']),
      gainTrend: _toDouble(json['gain_trend']),
      monthlyData: (json['monthly_data'] as List?)
              ?.map((e) => MonthlyData.fromJson(e))
              .toList() ??
          [],
      topProperties: (json['top_properties'] as List?)
              ?.map((e) => TopProperty.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_properties': totalProperties,
      'validated_properties': validatedProperties,
      'pending_properties': pendingProperties,
      'rejected_properties': rejectedProperties,
      'total_views': totalViews,
      'total_earnings': totalEarnings,
      'pending_earnings': pendingEarnings,
      'paid_earnings': paidEarnings,
      'conversion_rate': conversionRate,
      'gain_trend': gainTrend,
      'monthly_data': monthlyData.map((e) => e.toJson()).toList(),
      'top_properties': topProperties.map((e) => e.toJson()).toList(),
    };
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }
}

/// Données mensuelles pour les graphiques
class MonthlyData {
  final String month;
  final int year;
  final int propertiesAdded;
  final int propertiesValidated;
  final int views;
  final double earnings;
  final int inquiries;

  MonthlyData({
    this.month = '',
    this.year = 0,
    this.propertiesAdded = 0,
    this.propertiesValidated = 0,
    this.views = 0,
    this.earnings = 0,
    this.inquiries = 0,
  });

  factory MonthlyData.fromJson(Map<String, dynamic> json) {
    return MonthlyData(
      month: json['month'] ?? '',
      year: json['year'] ?? 0,
      propertiesAdded: json['properties_added'] ?? 0,
      propertiesValidated: json['properties_validated'] ?? 0,
      views: json['views'] ?? 0,
      earnings: _toDouble(json['earnings']),
      inquiries: json['inquiries'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'year': year,
      'properties_added': propertiesAdded,
      'properties_validated': propertiesValidated,
      'views': views,
      'earnings': earnings,
      'inquiries': inquiries,
    };
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  String get monthYear => '$month $year';
}

/// Propriété populaire pour le top des propriétés
class TopProperty {
  final int id;
  final String title;
  final String city;
  final String? thumbnailUrl;
  final int views;
  final int inquiries;
  final int starRating;
  final double commissionAmount;

  TopProperty({
    required this.id,
    this.title = '',
    this.city = '',
    this.thumbnailUrl,
    this.views = 0,
    this.inquiries = 0,
    this.starRating = 0,
    this.commissionAmount = 0,
  });

  factory TopProperty.fromJson(Map<String, dynamic> json) {
    return TopProperty(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      city: json['city'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      views: json['views'] ?? 0,
      inquiries: json['inquiries'] ?? 0,
      starRating: json['star_rating'] ?? 0,
      commissionAmount: _toDouble(json['commission_amount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'city': city,
      'thumbnail_url': thumbnailUrl,
      'views': views,
      'inquiries': inquiries,
      'star_rating': starRating,
      'commission_amount': commissionAmount,
    };
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }
}

/// Périodes disponibles pour les rapports de performance
enum PerformancePeriod {
  week('Cette semaine'),
  month('Ce mois'),
  quarter('Ce trimestre'),
  year('Cette année'),
  all('Tout');

  final String displayName;

  const PerformancePeriod(this.displayName);
}

