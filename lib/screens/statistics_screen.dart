import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../models/habit.dart';
import '../utils/theme.dart';

class StatisticsScreen extends StatefulWidget {
  final List<Habit> habits;

  const StatisticsScreen({super.key, required this.habits});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _selectedPeriod = 0; // 0: Week, 1: Month, 2: All Time

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  int _getTotalCompletions() {
    return widget.habits.fold(0, (sum, h) => sum + h.completedDates.length);
  }

  int _getAverageStreak() {
    if (widget.habits.isEmpty) return 0;
    int totalStreak = 0;
    for (final habit in widget.habits) {
      totalStreak = totalStreak + habit.getStreak();
    }
    return widget.habits.isNotEmpty ? (totalStreak ~/ widget.habits.length) : 0;
  }

  double _getCompletionRate() {
    if (widget.habits.isEmpty) return 0;
    int completed = 0;
    int total = 0;
    for (final habit in widget.habits) {
      completed = completed + habit.completedDates.length;
      total = total + (DateTime.now().difference(habit.createdDate).inDays + 1);
    }
    return total > 0 ? (completed / total) : 0;
  }

  int _getThisWeekCompletions() {
    final weekStart = DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
    int count = 0;
    for (final habit in widget.habits) {
      count = count + habit.completedDates.where((date) => date.isAfter(weekStart)).length;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistics'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Period Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _periodButton('Week', 0),
                      const SizedBox(width: 8),
                      _periodButton('Month', 1),
                      const SizedBox(width: 8),
                      _periodButton('All Time', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Main Stats Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatTile(
                      context,
                      'Total Habits',
                      widget.habits.length.toString(),
                      Icons.check_circle_outline,
                      Colors.blue,
                    ),
                    _buildStatTile(
                      context,
                      'Avg Streak',
                      _getAverageStreak().toString(),
                      Icons.local_fire_department_outlined,
                      Colors.orange,
                    ),
                    _buildStatTile(
                      context,
                      'Completions',
                      _getTotalCompletions().toString(),
                      Icons.emoji_events_outlined,
                      Colors.green,
                    ),
                    _buildStatTile(
                      context,
                      'This Week',
                      _getThisWeekCompletions().toString(),
                      Icons.calendar_today_outlined,
                      Colors.purple,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Completion Rate
                Text(
                  'Overall Completion Rate',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${(_getCompletionRate() * 100).toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Icon(
                            Iconsax.chart_2,
                            color: Colors.green,
                            size: 32,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _getCompletionRate(),
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Top Habits
                if (widget.habits.isNotEmpty) ...[
                  Text(
                    'Top Performing Habits',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...(widget.habits
                      .toList()
                      ..sort((a, b) => b.getStreak().compareTo(a.getStreak()))
                  )
                      .take(5)
                      .map(
                        (habit) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.dividerColor),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      habit.icon,
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          habit.name,
                                          style: Theme.of(context).textTheme.bodyLarge,
                                        ),
                                        Text(
                                          'Completed ${habit.completedDates.length} times',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text('🔥 '),
                                      Text(
                                        '${habit.getStreak()}',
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
                          ),
                        ),
                      ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _periodButton(String label, int index) {
    final isSelected = _selectedPeriod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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

  Widget _buildStatTile(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
