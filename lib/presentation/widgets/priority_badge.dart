import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/task_entity.dart';

class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final bool isDense;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.isDense = false,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    IconData icon;

    switch (priority) {
      case TaskPriority.high:
        textColor = AppColors.priorityHigh;
        bgColor = AppColors.priorityHighBg;
        icon = Icons.error_outline_rounded;
        break;
      case TaskPriority.medium:
        textColor = AppColors.priorityMedium;
        bgColor = AppColors.priorityMediumBg;
        icon = Icons.warning_amber_rounded;
        break;
      case TaskPriority.low:
        textColor = AppColors.priorityLow;
        bgColor = AppColors.priorityLowBg;
        icon = Icons.check_circle_outline_rounded;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDense ? 8 : 10,
        vertical: isDense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isDense ? 12 : 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            priority.displayName,
            style: TextStyle(
              fontSize: isDense ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
