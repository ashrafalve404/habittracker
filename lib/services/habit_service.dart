import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';

class HabitService {
  static const String _boxName = 'habits';
  late Box<Habit> _box;

  Future<void> init() async {
    try {
      Hive.registerAdapter(HabitAdapter());
    } catch (e) {
      // Adapter already registered
    }
    _box = await Hive.openBox<Habit>(_boxName);
  }

  Future<void> addHabit(Habit habit) async {
    await _box.put(habit.id, habit);
  }

  Future<void> updateHabit(Habit habit) async {
    await _box.put(habit.id, habit);
  }

  Future<void> deleteHabit(String id) async {
    await _box.delete(id);
  }

  List<Habit> getAllHabits() {
    return _box.values.toList();
  }

  Habit? getHabit(String id) {
    return _box.get(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  Box<Habit> getBox() => _box;
}
