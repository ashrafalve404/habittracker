import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:iconsax/iconsax.dart';
import '../models/habit.dart';
import '../utils/theme.dart';

class AddEditHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late AnimationController _animationController;

  String _selectedColor = AppTheme.habitColors[0].toString();
  IconData _selectedIcon = Icons.fitness_center;
  int _selectedFrequency = 1;

  // Map icon names to Material IconData
  static const Map<String, IconData> _iconMap = {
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

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _descriptionController = TextEditingController(text: widget.habit?.description ?? '');

    if (widget.habit != null) {
      _selectedColor = widget.habit!.color;
      _selectedIcon = _getIconData(widget.habit!.icon);
      _selectedFrequency = widget.habit!.frequency;
    }

    _animationController.forward();
  }

  IconData _getIconData(String iconName) {
    return _iconMap[iconName] ?? Icons.fitness_center;
  }

  String _getIconName(IconData icon) {
    return _iconMap.keys.firstWhere(
      (key) => _iconMap[key] == icon,
      orElse: () => 'fitness',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _saveHabit() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final habit = Habit(
      id: widget.habit?.id ?? const Uuid().v4(),
      name: _nameController.text,
      description: _descriptionController.text,
      color: _selectedColor,
      icon: _getIconName(_selectedIcon),
      createdDate: widget.habit?.createdDate ?? DateTime.now(),
      frequency: _selectedFrequency,
      completedDates: widget.habit?.completedDates ?? [],
    );

    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.habit == null ? 'New Habit' : 'Edit Habit'),
            leading: IconButton(
              icon: const Icon(Iconsax.close_circle),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton.icon(
                  onPressed: _saveHabit,
                  icon: const Icon(Iconsax.tick_circle),
                  label: const Text('Save'),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Selection
                Text(
                  'Select Icon',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _iconMap.entries.map((entry) {
                    final isSelected = _selectedIcon == entry.value;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = entry.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor.withValues(alpha: 0.2)
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : AppTheme.dividerColor,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          entry.value,
                          size: 28,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.textSecondaryColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Color Selection
                Text(
                  'Select Color',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: AppTheme.habitColors.map((color) {
                    final isSelected = _selectedColor == color.toString();
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color.toString()),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Habit Name
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Habit Name',
                    hintText: 'e.g., Morning Exercise',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(
                      _selectedIcon,
                      size: 24,
                      color: AppTheme.textSecondaryColor,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 60,
                      minHeight: 48,
                    ),
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),

                // Description
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Why is this habit important?',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  maxLines: 3,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Frequency Selection
                Text(
                  'Frequency',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _frequencyButton('Daily', 1),
                    _frequencyButton('Weekly', 7),
                    _frequencyButton('Monthly', 30),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _frequencyButton(String label, int value) {
    final isSelected = _selectedFrequency == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFrequency = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.dividerColor,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
