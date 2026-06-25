import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_tracker/models/activity.dart';

void main() {
  group('Activity Model Unit Tests', () {
    test('toMap should convert Activity to Map correctly', () {
      final date = DateTime(2026, 6, 25);
      final activity = Activity(
        id: 1,
        name: 'Morning Run',
        type: 'Running',
        duration: 30,
        calories: 300,
        steps: 5000,
        date: date,
      );

      final map = activity.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Morning Run');
      expect(map['type'], 'Running');
      expect(map['duration'], 30);
      expect(map['calories'], 300);
      expect(map['steps'], 5000);
      expect(map['date'], '2026-06-25');
    });

    test('fromMap should parse Activity from Map correctly', () {
      final map = {
        'id': 2,
        'name': 'Evening Yoga',
        'type': 'Yoga',
        'duration': 45,
        'calories': 150,
        'steps': null,
        'date': '2026-06-25',
      };

      final activity = Activity.fromMap(map);

      expect(activity.id, 2);
      expect(activity.name, 'Evening Yoga');
      expect(activity.type, 'Yoga');
      expect(activity.duration, 45);
      expect(activity.calories, 150);
      expect(activity.steps, isNull);
      expect(activity.date.year, 2026);
      expect(activity.date.month, 6);
      expect(activity.date.day, 25);
    });

    test('copyWith should copy Activity with updated values', () {
      final date = DateTime(2026, 6, 25);
      final activity = Activity(
        id: 3,
        name: 'Cycling Workout',
        type: 'Cycling',
        duration: 60,
        calories: 500,
        steps: null,
        date: date,
      );

      final updated = activity.copyWith(
        name: 'Super Cycling',
        calories: 600,
      );

      expect(updated.id, 3);
      expect(updated.name, 'Super Cycling');
      expect(updated.type, 'Cycling');
      expect(updated.duration, 60);
      expect(updated.calories, 600);
      expect(updated.steps, isNull);
      expect(updated.date, date);
    });
  });
}
