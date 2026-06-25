import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/activity_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/stats_card.dart';
import '../widgets/goal_progress_card.dart';
import '../widgets/activity_card.dart';
import 'add_activity_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayFormatted = DateFormat('EEEE, MMM d').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('FITNESS TRACKER'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () {
              // Quick date display
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Today is $todayFormatted'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<ActivityProvider>(
        builder: (context, provider, child) {
          final todayWorkouts = provider.todayActivities;

          return RefreshIndicator(
            onRefresh: () => provider.loadActivities(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 16,
                            ),
                          ),
                          const Text(
                            'Fitness Champion ⚡',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          todayFormatted,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Today's Stats Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: 'Calories',
                          value: '${provider.todayTotalCalories}',
                          unit: 'kcal',
                          icon: Icons.local_fire_department,
                          iconColor: AppTheme.coral,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatsCard(
                          title: 'Duration',
                          value: '${provider.todayTotalDuration}',
                          unit: 'mins',
                          icon: Icons.access_time,
                          iconColor: AppTheme.durationColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: StatsCard(
                          title: 'Steps',
                          value: provider.todayTotalSteps > 9999
                              ? '${(provider.todayTotalSteps / 1000).toStringAsFixed(1)}k'
                              : '${provider.todayTotalSteps}',
                          unit: 'steps',
                          icon: Icons.directions_walk,
                          iconColor: AppTheme.stepsColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Daily Goals Header
                  const Text(
                    "Today's Progress",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Daily Goal Progress Bars
                  GoalProgressCard(
                    title: 'Calorie Burn Goal',
                    currentValue: '${provider.todayTotalCalories}',
                    goalValue: '${provider.dailyCalorieGoal}',
                    progress: provider.calorieProgress,
                    icon: Icons.local_fire_department,
                    color: AppTheme.coral,
                    unit: 'kcal',
                  ),
                  GoalProgressCard(
                    title: 'Workout Duration Goal',
                    currentValue: '${provider.todayTotalDuration}',
                    goalValue: '${provider.dailyDurationGoal}',
                    progress: provider.durationProgress,
                    icon: Icons.timer,
                    color: AppTheme.durationColor,
                    unit: 'mins',
                  ),
                  GoalProgressCard(
                    title: 'Daily Steps Goal',
                    currentValue: '${provider.todayTotalSteps}',
                    goalValue: '${provider.dailyStepsGoal}',
                    progress: provider.stepsProgress,
                    icon: Icons.directions_walk,
                    color: AppTheme.stepsColor,
                    unit: 'steps',
                  ),
                  const SizedBox(height: 24),

                  // Today's Workouts Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Logged Workouts",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (todayWorkouts.isNotEmpty)
                        Text(
                          '${todayWorkouts.length} logged',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[400],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Today's Workouts Feed
                  if (todayWorkouts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fitness_center_rounded,
                            size: 48,
                            color: Colors.grey[750],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No workouts logged today yet',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap the floating "+" button to add your first session!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: todayWorkouts.length,
                      itemBuilder: (context, index) {
                        final activity = todayWorkouts[index];
                        return ActivityCard(
                          activity: activity,
                          onTap: () {
                            // Open Edit Screen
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
                            }
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
