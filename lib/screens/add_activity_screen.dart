import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import '../providers/activity_provider.dart';
import '../theme/app_theme.dart';

class AddActivityScreen extends StatefulWidget {
  final Activity? activity; // If null, we are in "Add Mode". If present, "Edit Mode".

  const AddActivityScreen({super.key, this.activity});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late String _name;
  late String _selectedType;
  late int _duration;
  late int _calories;
  late DateTime _selectedDate;

  final List<String> _activityTypes = [
    'Walking',
    'Running',
    'Cycling',
    'Gym',
    'Yoga',
    'Swimming',
    'Other',
  ];

  final Map<String, IconData> _activityIcons = {
    'Walking': Icons.directions_walk,
    'Running': Icons.directions_run,
    'Cycling': Icons.directions_bike,
    'Gym': Icons.fitness_center,
    'Yoga': Icons.self_improvement,
    'Swimming': Icons.pool,
    'Other': Icons.sports,
  };

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  bool get isEditMode => widget.activity != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final act = widget.activity!;
      _name = act.name;
      _selectedType = act.type;
      _duration = act.duration;
      _calories = act.calories;
      _selectedDate = act.date;
      _stepsController.text = act.steps?.toString() ?? '';
    } else {
      _name = '';
      _selectedType = 'Gym'; // Default selection
      _duration = 30;
      _calories = 200;
      _selectedDate = DateTime.now();
    }
    _updateDateTextField();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _updateDateTextField() {
    _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.cardBackground,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _updateDateTextField();
      });
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final parsedSteps = _stepsController.text.trim().isEmpty 
        ? null 
        : int.tryParse(_stepsController.text.trim());

    final provider = Provider.of<ActivityProvider>(context, listen: false);

    if (isEditMode) {
      final updatedActivity = widget.activity!.copyWith(
        name: _name,
        type: _selectedType,
        duration: _duration,
        calories: _calories,
        steps: parsedSteps,
        date: _selectedDate,
      );
      provider.updateActivity(updatedActivity);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout updated successfully!')),
      );
    } else {
      final newActivity = Activity(
        name: _name,
        type: _selectedType,
        duration: _duration,
        calories: _calories,
        steps: parsedSteps,
        date: _selectedDate,
      );
      provider.addActivity(newActivity);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout logged successfully!')),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'EDIT WORKOUT' : 'LOG WORKOUT'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Activity Name
                Text(
                  'Workout Name',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Evening Jog, Chest Day',
                    prefixIcon: Icon(Icons.fitness_center),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a name for the workout';
                    }
                    return null;
                  },
                  onSaved: (value) => _name = value!.trim(),
                ),
                const SizedBox(height: 20),

                // Activity Type Selection (Choice Chips)
                Text(
                  'Workout Type',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _activityTypes.map((type) {
                    final isSelected = _selectedType == type;
                    final icon = _activityIcons[type] ?? Icons.sports;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 16,
                            color: isSelected ? Colors.white : AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(type),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: AppTheme.primary,
                      backgroundColor: const Color(0xFF161926),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primary : AppTheme.border,
                        ),
                      ),
                      onSelected: (bool selected) {
                        if (selected) {
                          setState(() {
                            _selectedType = type;
                            // Pre-fill steps or prompt if user selects walking/running
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Row for Duration and Calories
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Duration
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Duration (mins)',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            initialValue: isEditMode ? _duration.toString() : '',
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'e.g. 30',
                              prefixIcon: Icon(Icons.timer_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              final dur = int.tryParse(value);
                              if (dur == null || dur <= 0) {
                                return 'Must be > 0';
                              }
                              return null;
                            },
                            onSaved: (value) => _duration = int.parse(value!.trim()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Calories Burned
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calories Burned',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            initialValue: isEditMode ? _calories.toString() : '',
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'e.g. 250',
                              prefixIcon: Icon(Icons.local_fire_department_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              final cal = int.tryParse(value);
                              if (cal == null || cal < 0) {
                                return 'Must be >= 0';
                              }
                              return null;
                            },
                            onSaved: (value) => _calories = int.parse(value!.trim()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Optional Steps & Date Picker Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Steps (Visible for all, but helpful especially for Walking/Running)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedType == 'Walking' || _selectedType == 'Running'
                                ? 'Steps'
                                : 'Steps (optional)',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _stepsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'e.g. 4500',
                              prefixIcon: Icon(Icons.directions_walk),
                            ),
                            validator: (value) {
                              if (value != null && value.trim().isNotEmpty) {
                                final st = int.tryParse(value);
                                if (st == null || st < 0) {
                                  return 'Must be >= 0';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Date Picker
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Workout Date',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _dateController,
                            readOnly: true,
                            onTap: () => _selectDate(context),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // Primary Save Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      isEditMode ? 'UPDATE WORKOUT' : 'SAVE WORKOUT',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
