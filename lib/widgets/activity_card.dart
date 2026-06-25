import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import '../theme/app_theme.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ActivityCard({
    super.key,
    required this.activity,
    this.onTap,
    this.onDelete,
  });

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'walking':
        return Icons.directions_walk;
      case 'running':
        return Icons.directions_run;
      case 'cycling':
        return Icons.directions_bike;
      case 'gym':
        return Icons.fitness_center;
      case 'yoga':
        return Icons.self_improvement;
      case 'swimming':
        return Icons.pool;
      default:
        return Icons.sports;
    }
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'walking':
        return AppTheme.stepsColor;
      case 'running':
        return AppTheme.coral;
      case 'cycling':
        return AppTheme.durationColor;
      case 'gym':
        return AppTheme.primary;
      case 'yoga':
        return Colors.purpleAccent;
      case 'swimming':
        return Colors.blue;
      default:
        return Colors.tealAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getColorForType(activity.type);
    final formattedDate = DateFormat('MMM dd, yyyy').format(activity.date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconForType(activity.type),
                  color: typeColor,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          activity.type,
                          style: TextStyle(
                            fontSize: 12,
                            color: typeColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•  $formattedDate',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '${activity.duration}m',
                          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.local_fire_department_outlined, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          '${activity.calories} kcal',
                          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                        ),
                        if (activity.steps != null && activity.steps! > 0) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.directions_walk, size: 12, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(
                            '${activity.steps}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                          ),
                        ],
                      ],
                    )
                  ],
                ),
              ),

              // Edit / Delete actions
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.coral, size: 20),
                  onPressed: () {
                    // Show confirmation dialog before deleting
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Delete Activity'),
                          content: const Text('Are you sure you want to delete this activity record?'),
                          actions: [
                            TextButton(
                              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                onDelete!();
                              },
                              child: const Text('Delete', style: TextStyle(color: AppTheme.coral, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
