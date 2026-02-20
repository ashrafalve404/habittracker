import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../models/habit.dart';
import '../utils/theme.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 0.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Parse color from the habit's color string
    Color habitColor;
    try {
      // Handle both formats: "Color(0xFF5B6BFF)" and "#5B6BFF"
      if (widget.habit.color.startsWith('Color(0x')) {
        final hexColor = widget.habit.color.substring(8, widget.habit.color.length - 1);
        habitColor = Color(int.parse(hexColor, radix: 16));
      } else if (widget.habit.color.startsWith('#')) {
        habitColor = Color(int.parse(widget.habit.color.substring(1), radix: 16));
      } else {
        habitColor = AppTheme.primaryColor;
      }
    } catch (e) {
      habitColor = AppTheme.primaryColor;
    }

    _colorAnimation = ColorTween(
      begin: Colors.grey.shade300,
      end: habitColor,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  IconData _getIconData(String iconName) {
    const iconMap = {
      'fitness': Icons.fitness_center,
      'book': Icons.auto_stories,
      'running': Icons.directions_run,
      'smile': Icons.sentiment_satisfied,
      'apple': Icons.apple,
      'cup': Icons.local_drink,
      'moon': Icons.nights_stay,
      'game': Icons.sports_esports,
      'edit': Icons.edit,
      'music': Icons.music_note,
      'leaf': Icons.eco,
      'brush': Icons.brush,
    };
    return iconMap[iconName] ?? Icons.fitness_center;
  }

  void _toggleHabit() {
    widget.habit.toggleToday();
    if (widget.habit.isCompletedToday()) {
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    } else {
      _animationController.reverse();
    }
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.habit.isCompletedToday();
    final streak = widget.habit.getStreak();

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotateAnimation.value,
              child: Card(
                elevation: isCompleted ? 4 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: isCompleted
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _colorAnimation.value ?? Colors.grey.shade300,
                              (_colorAnimation.value ?? Colors.grey.shade300)
                                  .withValues(alpha: 0.7),
                            ],
                          )
                        : null,
                    border: Border.all(
                      color: isCompleted
                          ? _colorAnimation.value ?? Colors.transparent
                          : AppTheme.dividerColor,
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              _getIconData(widget.habit.icon),
                              size: 32,
                              color: isCompleted ? Colors.white : AppTheme.textColor,
                            ),
                            if (streak > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Text('🔥 '),
                                    Text(
                                      '$streak',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.habit.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: isCompleted ? Colors.white : AppTheme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.habit.description,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isCompleted
                                ? Colors.white.withValues(alpha: 0.8)
                                : AppTheme.textSecondaryColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: widget.habit.getCompletionThisWeek() / 7,
                                minHeight: 6,
                                backgroundColor:
                                    isCompleted
                                        ? Colors.white.withValues(alpha: 0.3)
                                        : Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isCompleted
                                      ? Colors.white
                                      : _colorAnimation.value ?? Colors.grey.shade300,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: _toggleHabit,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted
                                      ? Colors.white
                                      : AppTheme.dividerColor,
                                  border: Border.all(
                                    color: isCompleted
                                        ? Colors.white
                                        : AppTheme.dividerColor,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  isCompleted
                                      ? Iconsax.verify
                                      : Iconsax.task_square,
                                  color: isCompleted
                                      ? _colorAnimation.value ?? Colors.grey.shade300
                                      : Colors.grey,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${widget.habit.getCompletionThisWeek()}/7 this week',
                              style: TextStyle(
                                fontSize: 12,
                                color: isCompleted
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : AppTheme.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Habit?'),
                                    content: Text(
                                      'Are you sure you want to delete "${widget.habit.name}"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          widget.onDelete();
                                        },
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: Icon(
                                Iconsax.trash,
                                size: 18,
                                color: isCompleted
                                    ? Colors.white.withValues(alpha: 0.6)
                                    : AppTheme.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
