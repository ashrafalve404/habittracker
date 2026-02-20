import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../utils/theme.dart';
import '../widgets/habit_card.dart';
import 'add_edit_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  final HabitService habitService;

  const HomeScreen({super.key, required this.habitService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _listAnimationController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  late Animation<Offset> _fabSlideAnimation;
  List<Habit> _habits = [];

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fabScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fabAnimationController,
        curve: Curves.elasticOut,
      ),
    );
    
    _fabSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _fabAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadHabits();
    _listAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _fabAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _loadHabits() {
    setState(() {
      _habits = widget.habitService.getAllHabits();
      _habits.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    });
  }

  Future<void> _addHabit() async {
    final result = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditHabitScreen(),
        fullscreenDialog: true,
      ),
    );

    if (result != null) {
      await widget.habitService.addHabit(result);
      _loadHabits();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit added successfully! 🎉'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _editHabit(Habit habit) async {
    final result = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditHabitScreen(habit: habit),
        fullscreenDialog: true,
      ),
    );

    if (result != null) {
      await widget.habitService.updateHabit(result);
      _loadHabits();
    }
  }

  Future<void> _deleteHabit(Habit habit) async {
    await widget.habitService.deleteHabit(habit.id);
    _loadHabits();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Habit deleted'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _toggleHabit(Habit habit) {
    widget.habitService.updateHabit(habit);
    _loadHabits();
  }

  int _calculateTotalStreak() {
    if (_habits.isEmpty) return 0;
    // Simple calculation: average of all streaks
    int totalStreak = 0;
    for (final habit in _habits) {
      totalStreak += habit.getStreak();
    }
    return _habits.isNotEmpty ? (totalStreak ~/ _habits.length) : 0;
  }

  int _calculateCompletionRate() {
    if (_habits.isEmpty) return 0;
    int totalCompleted = 0;
    int totalDays = 0;
    for (final habit in _habits) {
      totalCompleted += habit.completedDates.length;
      totalDays += DateTime.now().difference(habit.createdDate).inDays + 1;
    }
    return totalDays > 0 ? ((totalCompleted / totalDays) * 100).toInt() : 0;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());
    final completedToday = _habits.where((h) => h.isCompletedToday()).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadHabits();
        },
        child: CustomScrollView(
          slivers: [
            // Header Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      today,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Welcome back! 👋',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 24),

                    // Stats Grid
                    _buildAnimatedStatsGrid(context, completedToday),
                  ],
                ),
              ),
            ),

            // Habits List
            if (_habits.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.box,
                        size: 64,
                        color: AppTheme.textSecondaryColor.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No habits yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start building better habits today',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _addHabit,
                        icon: const Icon(Iconsax.add),
                        label: const Text('Create Habit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final habit = _habits[index];
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _listAnimationController,
                            curve: Interval(
                              (index * 0.1).clamp(0.0, 1.0),
                              ((index * 0.1) + 0.3).clamp(0.0, 1.0),
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: HabitCard(
                            habit: habit,
                            onTap: () => _editHabit(habit),
                            onToggle: () => _toggleHabit(habit),
                            onDelete: () => _deleteHabit(habit),
                          ),
                        ),
                      );
                    },
                    childCount: _habits.length,
                  ),
                ),
              ),

            // Bottom spacing
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 32),
              sliver: SliverToBoxAdapter(child: Container()),
            ),
          ],
        ),
      ),
      floatingActionButton: SlideTransition(
        position: _fabSlideAnimation,
        child: ScaleTransition(
          scale: _fabScaleAnimation,
          child: FloatingActionButton(
            onPressed: _addHabit,
            tooltip: 'Add Habit',
            backgroundColor: AppTheme.primaryColor,
            elevation: 8,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedStatsGrid(BuildContext context, int completedToday) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Today',
                '$completedToday/${_habits.length}',
                Icons.check_circle_outline,
                Colors.blue.shade100,
                0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Streak',
                _calculateTotalStreak().toString(),
                Icons.local_fire_department_outlined,
                Colors.orange.shade100,
                1,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Rate',
                '${_calculateCompletionRate()}%',
                Icons.trending_up_outlined,
                Colors.green.shade100,
                2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color bgColor,
    int index,
  ) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _listAnimationController,
          curve: Interval(
            (index * 0.15).clamp(0.0, 0.7),
            ((index * 0.15) + 0.3).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
      child: FadeTransition(
        opacity: _listAnimationController,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: bgColor.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: bgColor.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: _getIconColor(bgColor),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getIconColor(Color bgColor) {
    if (bgColor == Colors.blue.shade100) return Colors.blue.shade600;
    if (bgColor == Colors.orange.shade100) return Colors.orange.shade600;
    return Colors.green.shade600;
  }
}
