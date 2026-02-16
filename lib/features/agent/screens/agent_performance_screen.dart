import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/agent_provider.dart';
import '../../../core/models/agent_performance.dart';

class AgentPerformanceScreen extends StatefulWidget {
  const AgentPerformanceScreen({super.key});

  @override
  State<AgentPerformanceScreen> createState() => _AgentPerformanceScreenState();
}

class _AgentPerformanceScreenState extends State<AgentPerformanceScreen> {
  String _selectedPeriod = 'month';
  final List<String> _periods = [
    'week',
    'month',
    'quarter',
    'year',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPerformanceData();
    });
  }

  Future<void> _loadPerformanceData() async {
    final agentProvider = context.read<AgentProvider>();
    await agentProvider.fetchPerformance(period: _selectedPeriod);
  }

  @override
  Widget build(BuildContext context) {
    final agentProvider = context.watch<AgentProvider>();
    final performance = agentProvider.performance;
    final currencyFormat = NumberFormat('#,##0', 'fr_FR');
    final dateFormat = DateFormat('MMM yyyy', 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Performances'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPerformanceData,
          ),
        ],
      ),
      body: agentProvider.isLoading && performance == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPerformanceData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sélecteur de période
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            const Text(
                              'Période:',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            const Spacer(),
                            DropdownButton<String>(
                              value: _selectedPeriod,
                              items: _periods.map((period) {
                                String label = '';
                                switch (period) {
                                  case 'week':
                                    label = 'Cette semaine';
                                    break;
                                  case 'month':
                                    label = 'Ce mois';
                                    break;
                                  case 'quarter':
                                    label = 'Ce trimestre';
                                    break;
                                  case 'year':
                                    label = 'Cette année';
                                    break;
                                }
                                return DropdownMenuItem(
                                  value: period,
                                  child: Text(label),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedPeriod = value);
                                  _loadPerformanceData();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),

                    // Stats cards principales
                    if (performance != null) ...[
                      _buildMainStats(performance, currencyFormat),
                      const SizedBox(height: 20),

                      // Graphique évolution
                      if (performance.monthlyData.isNotEmpty)
                        _buildMonthlyChart(performance.monthlyData, dateFormat, currencyFormat),
                      
                      const SizedBox(height: 20),

                      // Top propriétés
                      if (performance.topProperties.isNotEmpty)
                        _buildTopProperties(performance.topProperties, currencyFormat),
                      
                      const SizedBox(height: 20),

                      // Tendance des gains
                      _buildGainTrend(performance),
                    ] else ...[
                      _buildEmptyState(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMainStats(AgentPerformance performance, NumberFormat currencyFormat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aperçu des Performances',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        // Première ligne - Propriétés
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.home_work,
                title: 'Total Propriétés',
                value: performance.totalProperties.toString(),
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.check_circle,
                title: 'Validées',
                value: performance.validatedProperties.toString(),
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.pending_actions,
                title: 'En Attente',
                value: performance.pendingProperties.toString(),
                color: Colors.orange,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),

        // Deuxième ligne - Ventes et conversions
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.visibility,
                title: 'Vues Totales',
                value: performance.totalViews.toString(),
                color: Colors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.trending_up,
                title: 'Conversions',
                value: '${performance.conversionRate.toStringAsFixed(1)}%',
                color: Colors.teal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.attach_money,
                title: 'Gains Période',
                value: currencyFormat.format(performance.totalEarnings),
                color: Colors.green.shade700,
                subtitle: 'XOF',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    String? subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyChart(List<MonthlyData> monthlyData, DateFormat dateFormat, NumberFormat currencyFormat) {
    // Calculer le max pour l'échelle
    double maxAmount = 0;
    for (var data in monthlyData) {
      if (data.earnings > maxAmount) maxAmount = data.earnings;
    }
    if (maxAmount == 0) maxAmount = 100000; // Valeur par défaut

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Évolution des Gains',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Bar chart simple
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: monthlyData.map((data) {
                  final height = (data.earnings / maxAmount) * 120;
                  final monthLabel = '${data.month.substring(0, 3)}';
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Tooltip
                        Tooltip(
                          message: '${data.month} ${data.year}: ${currencyFormat.format(data.earnings)} XOF',
                          child: Container(
                            height: height < 10 ? 10 : height,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).primaryColor,
                                  Theme.of(context).primaryColor.withValues(alpha: 0.7 * 255),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          monthLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProperties(List<TopProperty> topProperties, NumberFormat currencyFormat) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 8),
                const Text(
                  'Top Propriétés',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topProperties.length,
              itemBuilder: (context, index) {
                final property = topProperties[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      // Rang
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: index < 3 ? Colors.amber : Colors.grey[300],
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Text(
                            '#${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: index < 3 ? Colors.white : Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Photo placeholder
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: (property.thumbnailUrl?.isNotEmpty ?? false)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  property.thumbnailUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                    Icons.home_work,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.home_work,
                                color: Colors.grey,
                              ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Infos
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              property.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.visibility, size: 12, color: Colors.purple),
                                const SizedBox(width: 4),
                                Text(
                                  '${property.views} vues',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Icon(Icons.attach_money, size: 12, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  currencyFormat.format(property.commissionAmount),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGainTrend(AgentPerformance performance) {
    final trend = performance.gainTrend;
    IconData trendIcon;
    Color trendColor;
    String trendText;

    if (trend > 0) {
      trendIcon = Icons.trending_up;
      trendColor = Colors.green;
      trendText = '+${trend.toStringAsFixed(1)}% vs période précédente';
    } else if (trend < 0) {
      trendIcon = Icons.trending_down;
      trendColor = Colors.red;
      trendText = '${trend.toStringAsFixed(1)}% vs période précédente';
    } else {
      trendIcon = Icons.trending_flat;
      trendColor = Colors.grey;
      trendText = 'Stable vs période précédente';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: trendColor.withValues(alpha: 0.1 * 255),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(trendIcon, color: trendColor, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tendance des Gains',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  trendText,
                  style: TextStyle(
                    fontSize: 13,
                    color: trendColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.analytics_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune donnée',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vos performances apparaîtront ici',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}



