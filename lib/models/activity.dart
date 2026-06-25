class Activity {
  final int? id;
  final String name;
  final String type; // Walking, Running, Cycling, Gym, Yoga, Other
  final int duration; // in minutes
  final int calories;
  final int? steps; // optional
  final DateTime date;

  Activity({
    this.id,
    required this.name,
    required this.type,
    required this.duration,
    required this.calories,
    this.steps,
    required this.date,
  });

  // Convert Activity into a Map. The keys must correspond to the database columns.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'duration': duration,
      'calories': calories,
      'steps': steps,
      'date': date.toIso8601String().split('T')[0], // Store date only (YYYY-MM-DD)
    };
  }

  // Extract an Activity object from a Map.
  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      duration: map['duration'] as int,
      calories: map['calories'] as int,
      steps: map['steps'] as int?,
      date: DateTime.parse(map['date'] as String),
    );
  }

  // Create a copy of the activity with overridden properties.
  Activity copyWith({
    int? id,
    String? name,
    String? type,
    int? duration,
    int? calories,
    int? steps,
    DateTime? date,
  }) {
    return Activity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      steps: steps ?? this.steps,
      date: date ?? this.date,
    );
  }
}
