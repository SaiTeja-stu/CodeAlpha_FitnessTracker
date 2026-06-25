import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/activity_provider.dart';
import '../widgets/activity_card.dart';
import '../theme/app_theme.dart';
import '../models/activity.dart';
import 'add_activity_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  // Group activities by date key
  Map<String, List<Activity>> _groupActivities(List<Activity> activities) {
    final Map<String, List<Activity>> grouped = {};
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final yesterdayStr = DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1)));

    for (final activity in activities) {
      final dateStr = DateFormat('yyyy-MM-dd').format(activity.date);
      String key;

      if (dateStr == todayStr) {
        key = 'Today';
      } else if (dateStr == yesterdayStr) {
        key = 'Yesterday';
      } else {
        key = DateFormat('EEEE, MMM dd, yyyy').format(activity.date);
      }

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(activity);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WORKOUT HISTORY'),
      ),
      body: Consumer<ActivityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final activities = provider.activities;

          if (activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_toggle_off,
                    size: 64,
                    color: Colors.grey[750],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No workout history yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All your recorded exercises will appear here.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          final groupedActivities = _groupActivities(activities);
          final dateKeys = groupedActivities.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: dateKeys.length,
            itemBuilder: (context, index) {
              final dateKey = dateKeys[index];
              final list = groupedActivities[dateKey]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Group Date Header
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
                    child: Text(
                      dateKey,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: dateKey == 'Today' || dateKey == 'Yesterday'
                            ? AppTheme.primary
                            : Colors.grey[400],
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  // Activities in this date group
                  for (final activity in list)
                    ActivityCard(
                      activity: activity,
                      onTap: () {
                        // Open Edit Form
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddActivityScreen(activity: activity),
                          ),
                        );
                      },
                      onDelete: () {
                        if (activity.id != null) {
                          provider.deleteActivity(activity.id!);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Activity deleted'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
