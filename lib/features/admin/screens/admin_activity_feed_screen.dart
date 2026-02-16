// lib/features/admin/screens/admin_activity_feed_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/activity_provider.dart';
import '../../../core/models/activity.dart';

class AdminActivityFeedScreen extends StatefulWidget {
  const AdminActivityFeedScreen({super.key});

  @override
  State<AdminActivityFeedScreen> createState() => _AdminActivityFeedScreenState();
}

class _AdminActivityFeedScreenState extends State<AdminActivityFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadActivities();
  }

  void _loadActivities() {
    final activityProvider = context.read<ActivityProvider>();
    activityProvider.fetchActivities(refresh: true);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flux d\'Activité'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadActivities(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _selectedFilter = value == 'all' ? null : value);
              context.read<ActivityProvider>().fetchActivities(refresh: true);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Toutes les activités')),
              const PopupMenuItem(value: 'property_created', child: Text('Créations de propriétés')),
              const PopupMenuItem(value: 'property_deleted', child: Text('Suppressions')),
              const PopupMenuItem(value: 'property_occupied', child: Text('Occupations')),
              const PopupMenuItem(value: 'user_registered', child: Text('Nouveaux utilisateurs')),
              const PopupMenuItem(value: 'transaction_completed', child: Text('Transactions')),
              const PopupMenuItem(value: 'conversation_started', child: Text('Conversations')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Liste'),
            Tab(text: 'Par Date'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildListView(),
          _buildByDateView(),
        ],
      ),
    );
  }

  Widget _buildListView() {
    return Consumer<ActivityProvider>(
      builder: (context, activityProvider, _) {
        if (activityProvider.isLoading && activityProvider.activities.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (activityProvider.activities.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => activityProvider.fetchActivities(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activityProvider.activities.length + (activityProvider.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= activityProvider.activities.length) {
                return activityProvider.isLoadingMore
                    ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                    : const SizedBox.shrink();
              }

              final activity = activityProvider.activities[index];
              return ActivityTile(activity: activity);
            },
          ),
        );
      },
    );
  }

  Widget _buildByDateView() {
    return Consumer<ActivityProvider>(
      builder: (context, activityProvider, _) {
        if (activityProvider.isLoading && activityProvider.activitiesByDate.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (activityProvider.activitiesByDate.isEmpty) {
          return _buildEmptyState();
        }

        final sortedDates = activityProvider.activitiesByDate.keys.toList()
          ..sort((a, b) => DateTime.parse(b).compareTo(DateTime.parse(a)));

        return RefreshIndicator(
          onRefresh: () => activityProvider.fetchActivitiesByDate(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDates.length,
            itemBuilder: (context, index) {
              final date = sortedDates[index];
              final activities = activityProvider.activitiesByDate[date]!;
              final dateTime = DateTime.parse(date);
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(dateTime, activities.length),
                  const SizedBox(height: 8),
                  ...activities.map((activity) => ActivityTile(activity: activity)),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDateHeader(DateTime date, int count) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activityDay = DateTime(date.year, date.month, date.day);

    String dateLabel;
    if (activityDay == today) {
      dateLabel = 'Aujourd\'hui';
    } else if (activityDay == today.subtract(const Duration(days: 1))) {
      dateLabel = 'Hier';
    } else {
      dateLabel = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5).withValues(alpha: 0.1 * 255),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 16, color: Color(0xFF1E88E5)),
          const SizedBox(width: 8),
          Text(
            dateLabel,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E88E5),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune activité',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Les activités de la plateforme apparaîtront ici',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final Activity activity;

  const ActivityTile({super.key, required this.activity});

  Color _getColorForType(String type) {
    switch (type) {
      case 'property_created':
        return Colors.green;
      case 'property_deleted':
        return Colors.red;
      case 'property_occupied':
        return Colors.blue;
      case 'user_registered':
        return Colors.purple;
      case 'transaction_completed':
        return Colors.amber;
      case 'conversation_started':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForType(activity.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _navigateToDetail(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1 * 255),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    activity.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.getTypeLabel(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          activity.formattedDate,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.message,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                    if (activity.userName != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.person, size: 14, color: color),
                          const SizedBox(width: 4),
                          Text(
                            activity.userName!,
                            style: TextStyle(
                              fontSize: 12,
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (activity.userType != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              '(${activity.userType})',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                    if (activity.propertyTitle != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.home, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              activity.propertyTitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context) {
    // Navigate based on activity type
    if (activity.propertyId != null) {
      // Navigate to property detail
    } else if (activity.userId != null) {
      // Navigate to user detail
    } else if (activity.transactionId != null) {
      // Navigate to transaction detail
    } else if (activity.conversationId != null) {
      // Navigate to conversation
    }
  }
}

