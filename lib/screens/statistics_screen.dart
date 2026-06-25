import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../widgets/stats_card.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('STATISTICS'),
      ),
      body: Consumer<ActivityProvider>(
        builder: (context, provider, child) {
          final workouts = provider.activities;

          if (workouts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 64,
                    color: Colors.grey[750],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No stats available yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Log a workout to view your metrics.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          // Calculate workout type distribution
          final Map<String, int> typeCounts = {};
          final Map<String, int> typeDurations = {};
          for (final activity in workouts) {
            typeCounts[activity.type] = (typeCounts[activity.type] ?? 0) + 1;
            typeDurations[activity.type] = (typeDurations[activity.type] ?? 0) + activity.duration;
          }

          final weeklyData = provider.weeklySummary;
          final maxWeeklyCal = weeklyData.fold<int>(
            provider.dailyCalorieGoal,
            (maxVal, day) => day['calories'] > maxVal ? day['calories'] : maxVal,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // All-time Metrics Header
                const Text(
                  'Lifetime Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                // 2x2 Grid for lifetime statistics
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: [
                    StatsCard(
                      title: 'Total Workouts',
                      value: '${provider.totalWorkouts}',
                      unit: 'sessions',
                      icon: Icons.fitness_center,
                      iconColor: AppTheme.primary,
                      gradientColors: const [Color(0xFF6366F1), Color(0xFF4F46E5)],
                    ),
                    StatsCard(
                      title: 'Total Calories',
                      value: provider.totalCalories > 99999
                          ? '${(provider.totalCalories / 1000).toStringAsFixed(1)}k'
                          : '${provider.totalCalories}',
                      unit: 'kcal burned',
                      icon: Icons.local_fire_department,
                      iconColor: AppTheme.coral,
                      gradientColors: const [Color(0xFFEF4444), Color(0xFFDC2626)],
                    ),
                    StatsCard(
                      title: 'Total Duration',
                      value: provider.totalDuration > 599
                          ? '${(provider.totalDuration / 60).toStringAsFixed(1)}h'
                          : '${provider.totalDuration}',
                      unit: provider.totalDuration > 599 ? 'hours active' : 'minutes active',
                      icon: Icons.timer,
                      iconColor: AppTheme.durationColor,
                      gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
                    ),
                    StatsCard(
                      title: 'Total Steps',
                      value: provider.totalSteps > 99999
                          ? '${(provider.totalSteps / 1000).toStringAsFixed(1)}k'
                          : '${provider.totalSteps}',
                      unit: 'steps walked',
                      icon: Icons.directions_walk,
                      iconColor: AppTheme.stepsColor,
                      gradientColors: const [Color(0xFF06B6D4), Color(0xFF0891B2)],
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Weekly Progress Section
                const Text(
                  'Calories Burned (Last 7 Days)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: weeklyData.map((day) {
                        final cal = day['calories'] as int;
                        final double progress = maxWeeklyCal == 0 ? 0.0 : cal / maxWeeklyCal;
                        final isToday = day['date'] == DateTime.now().toIso8601String().split('T')[0];

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              // Day label
                              SizedBox(
                                width: 45,
                                child: Text(
                                  day['day'],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                    color: isToday ? AppTheme.primary : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Progress bar
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 12,
                                        backgroundColor: Colors.grey[850],
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          isToday ? AppTheme.primary : AppTheme.coral,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Calorie value
                              SizedBox(
                                width: 80,
                                child: Text(
                                  '$cal kcal',
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                                    color: isToday ? AppTheme.primary : Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Workout Distribution
                const Text(
                  'Workout Distribution',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: typeCounts.entries.map((entry) {
                        final type = entry.key;
                        final count = entry.value;
                        final duration = typeDurations[type] ?? 0;
                        final double percentage = provider.totalDuration == 0
                            ? 0.0
                            : duration / provider.totalDuration;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    type,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '$count logs (${duration}m)',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: percentage,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey[850],
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
