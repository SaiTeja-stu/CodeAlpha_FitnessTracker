import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../services/database_helper.dart';

class ActivityProvider with ChangeNotifier {
  List<Activity> _activities = [];
  bool _isLoading = false;

  // Default Daily Goals
  final int dailyCalorieGoal = 600;
  final int dailyDurationGoal = 45; // minutes
  final int dailyStepsGoal = 10000;

  List<Activity> get activities => _activities;
  bool get isLoading => _isLoading;

  // Load activities from DB
  Future<void> loadActivities() async {
    _isLoading = true;
    notifyListeners();

    try {
      _activities = await DatabaseHelper.instance.getActivities();
    } catch (e) {
      debugPrint('Error loading activities: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new activity
  Future<void> addActivity(Activity activity) async {
    try {
      final id = await DatabaseHelper.instance.insertActivity(activity);
      final newActivity = activity.copyWith(id: id);
      // Insert at the beginning or reload
      _activities.insert(0, newActivity);
      _activities.sort((a, b) => b.date.compareTo(a.date)); // Keep sorted
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding activity: $e');
    }
  }

  // Update an existing activity
  Future<void> updateActivity(Activity activity) async {
    try {
      await DatabaseHelper.instance.updateActivity(activity);
      final index = _activities.indexWhere((element) => element.id == activity.id);
      if (index != -1) {
        _activities[index] = activity;
        _activities.sort((a, b) => b.date.compareTo(a.date)); // Re-sort
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating activity: $e');
    }
  }

  // Delete an activity
  Future<void> deleteActivity(int id) async {
    try {
      await DatabaseHelper.instance.deleteActivity(id);
      _activities.removeWhere((element) => element.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting activity: $e');
    }
  }

  // TODAY'S CALCULATED STATS
  List<Activity> get todayActivities {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    return _activities.where((activity) {
      final activityStr = activity.date.toIso8601String().split('T')[0];
      return activityStr == todayStr;
    }).toList();
  }

  int get todayTotalCalories {
    return todayActivities.fold(0, (sum, activity) => sum + activity.calories);
  }

  int get todayTotalDuration {
    return todayActivities.fold(0, (sum, activity) => sum + activity.duration);
  }

  int get todayTotalSteps {
    return todayActivities.fold(0, (sum, activity) => sum + (activity.steps ?? 0));
  }

  // Goal Progress Percentages (capped at 1.0)
  double get calorieProgress {
    if (dailyCalorieGoal == 0) return 0.0;
    final progress = todayTotalCalories / dailyCalorieGoal;
    return progress > 1.0 ? 1.0 : progress;
  }

  double get durationProgress {
    if (dailyDurationGoal == 0) return 0.0;
    final progress = todayTotalDuration / dailyDurationGoal;
    return progress > 1.0 ? 1.0 : progress;
  }

  double get stepsProgress {
    if (dailyStepsGoal == 0) return 0.0;
    final progress = todayTotalSteps / dailyStepsGoal;
    return progress > 1.0 ? 1.0 : progress;
  }

  // LIFETIME STATS
  int get totalWorkouts => _activities.length;

  int get totalCalories => _activities.fold(0, (sum, activity) => sum + activity.calories);

  int get totalDuration => _activities.fold(0, (sum, activity) => sum + activity.duration);

  int get totalSteps => _activities.fold(0, (sum, activity) => sum + (activity.steps ?? 0));

  // WEEKLY ANALYTICS (Last 7 Days)
  List<Map<String, dynamic>> get weeklySummary {
    final List<Map<String, dynamic>> summary = [];
    final today = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final dayStr = day.toIso8601String().split('T')[0];

      // Sum calories for this specific date
      final dailyCalories = _activities
          .where((activity) => activity.date.toIso8601String().split('T')[0] == dayStr)
          .fold(0, (sum, activity) => sum + activity.calories);

      summary.add({
        'day': _getDayName(day.weekday),
        'date': dayStr,
        'calories': dailyCalories,
      });
    }

    return summary;
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}
