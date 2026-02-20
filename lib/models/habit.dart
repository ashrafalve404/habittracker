import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late String color;

  @HiveField(4)
  late String icon;

  @HiveField(5)
  late DateTime createdDate;

  @HiveField(6)
  late List<DateTime> completedDates;

  @HiveField(7)
  late int frequency; // 1: Daily, 7: Weekly, 30: Monthly

  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
    required this.createdDate,
    required this.frequency,
    List<DateTime>? completedDates,
  }) : completedDates = completedDates ?? [];

  bool isCompletedToday() {
    final today = DateTime.now();
    return completedDates.any((date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day);
  }

  void toggleToday() {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final index = completedDates.indexWhere((date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day);

    if (index != -1) {
      completedDates.removeAt(index);
    } else {
      completedDates.add(today);
    }
  }

  int getStreak() {
    if (completedDates.isEmpty) return 0;

    final sorted = completedDates.toList()..sort((a, b) => b.compareTo(a));
    int streak = 1;
    DateTime currentDate = sorted[0];

    for (int i = 1; i < sorted.length; i++) {
      final previousDate = currentDate.subtract(Duration(days: 1));
      if (sorted[i].year == previousDate.year &&
          sorted[i].month == previousDate.month &&
          sorted[i].day == previousDate.day) {
        streak++;
        currentDate = sorted[i];
      } else {
        break;
      }
    }

    return streak;
  }

  int getCompletionThisWeek() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return completedDates.where((date) => date.isAfter(weekStart)).length;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
      'icon': icon,
      'createdDate': createdDate.toIso8601String(),
      'completedDates': completedDates.map((d) => d.toIso8601String()).toList(),
      'frequency': frequency,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      color: map['color'],
      icon: map['icon'],
      createdDate: DateTime.parse(map['createdDate']),
      completedDates: (map['completedDates'] as List?)
          ?.map((d) => DateTime.parse(d.toString()))
          .toList(),
      frequency: map['frequency'] ?? 1,
    );
  }
}
