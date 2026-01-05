import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/models/task_model.dart';
import '../../data/models/goal_model.dart';
import '../../data/models/habit_model.dart';
import '../../data/models/reflection_model.dart';
import '../constants/app_constants.dart';

class StorageService extends GetxService {
  late final GetStorage _storage;

  Future<StorageService> init() async {
    _storage = GetStorage();
    return this;
  }

  // Generic methods
  T? read<T>(String key) => _storage.read<T>(key);
  Future<void> write(String key, dynamic value) => _storage.write(key, value);
  Future<void> remove(String key) => _storage.remove(key);
  Future<void> clear() => _storage.erase();

  // ==================== TASKS ====================
  
  List<Task> getTasks() {
    final tasksJson = _storage.read<List>(AppConstants.storageKeyTasks);
    if (tasksJson == null) return [];
    return tasksJson
        .map((json) => Task.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final tasksJson = tasks.map((t) => t.toJson()).toList();
    await _storage.write(AppConstants.storageKeyTasks, tasksJson);
  }

  Future<void> addTask(Task task) async {
    final tasks = getTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  Future<void> updateTask(Task task) async {
    final tasks = getTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await saveTasks(tasks);
    }
  }

  Future<void> deleteTask(String taskId) async {
    final tasks = getTasks();
    tasks.removeWhere((t) => t.id == taskId);
    await saveTasks(tasks);
  }

  // Get tasks for a specific date
  List<Task> getTasksForDate(DateTime date) {
    return getTasks().where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.year == date.year &&
          task.dueDate!.month == date.month &&
          task.dueDate!.day == date.day;
    }).toList();
  }

  // Get overdue tasks
  List<Task> getOverdueTasks() {
    return getTasks()
        .where((task) =>
            task.isOverdue && task.status != TaskStatus.completed)
        .toList();
  }

  // ==================== GOALS ====================
  
  List<Goal> getGoals() {
    final goalsJson = _storage.read<List>(AppConstants.storageKeyGoals);
    if (goalsJson == null) return [];
    return goalsJson
        .map((json) => Goal.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<void> saveGoals(List<Goal> goals) async {
    final goalsJson = goals.map((g) => g.toJson()).toList();
    await _storage.write(AppConstants.storageKeyGoals, goalsJson);
  }

  Future<void> addGoal(Goal goal) async {
    final goals = getGoals();
    goals.add(goal);
    await saveGoals(goals);
  }

  Future<void> updateGoal(Goal goal) async {
    final goals = getGoals();
    final index = goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      goals[index] = goal;
      await saveGoals(goals);
    }
  }

  Future<void> deleteGoal(String goalId) async {
    final goals = getGoals();
    goals.removeWhere((g) => g.id == goalId);
    await saveGoals(goals);
  }

  // Get goals by timeframe
  List<Goal> getGoalsByTimeframe(GoalTimeframe timeframe) {
    return getGoals().where((g) => g.timeframe == timeframe).toList();
  }

  // ==================== HABITS ====================
  
  List<Habit> getHabits() {
    final habitsJson = _storage.read<List>(AppConstants.storageKeyHabits);
    if (habitsJson == null) return [];
    return habitsJson
        .map((json) => Habit.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final habitsJson = habits.map((h) => h.toJson()).toList();
    await _storage.write(AppConstants.storageKeyHabits, habitsJson);
  }

  Future<void> addHabit(Habit habit) async {
    final habits = getHabits();
    habits.add(habit);
    await saveHabits(habits);
  }

  Future<void> updateHabit(Habit habit) async {
    final habits = getHabits();
    final index = habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      habits[index] = habit;
      await saveHabits(habits);
    }
  }

  Future<void> deleteHabit(String habitId) async {
    final habits = getHabits();
    habits.removeWhere((h) => h.id == habitId);
    await saveHabits(habits);
  }

  // ==================== REFLECTIONS ====================
  
  List<Reflection> getReflections() {
    final reflectionsJson =
        _storage.read<List>(AppConstants.storageKeyReflections);
    if (reflectionsJson == null) return [];
    return reflectionsJson
        .map((json) => Reflection.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<void> saveReflections(List<Reflection> reflections) async {
    final reflectionsJson = reflections.map((r) => r.toJson()).toList();
    await _storage.write(AppConstants.storageKeyReflections, reflectionsJson);
  }

  Future<void> addReflection(Reflection reflection) async {
    final reflections = getReflections();
    reflections.add(reflection);
    await saveReflections(reflections);
  }

  Future<void> updateReflection(Reflection reflection) async {
    final reflections = getReflections();
    final index = reflections.indexWhere((r) => r.id == reflection.id);
    if (index != -1) {
      reflections[index] = reflection;
      await saveReflections(reflections);
    }
  }

  // Get reflection for a specific date
  Reflection? getReflectionForDate(DateTime date) {
    final reflections = getReflections();
    try {
      return reflections.firstWhere((r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day);
    } catch (_) {
      return null;
    }
  }

  // ==================== USER SETTINGS ====================
  
  bool isOnboarded() {
    return _storage.read<bool>(AppConstants.storageKeyOnboarded) ?? false;
  }

  Future<void> setOnboarded(bool value) async {
    await _storage.write(AppConstants.storageKeyOnboarded, value);
  }

  String? getUserName() {
    return _storage.read<String>(AppConstants.storageKeyUserName);
  }

  Future<void> setUserName(String name) async {
    await _storage.write(AppConstants.storageKeyUserName, name);
  }

  int getCurrentStreak() {
    return _storage.read<int>(AppConstants.storageKeyStreak) ?? 0;
  }

  Future<void> setCurrentStreak(int streak) async {
    await _storage.write(AppConstants.storageKeyStreak, streak);
  }

  String? getLastActiveDate() {
    return _storage.read<String>(AppConstants.storageKeyLastActiveDate);
  }

  Future<void> setLastActiveDate(String date) async {
    await _storage.write(AppConstants.storageKeyLastActiveDate, date);
  }

  // Get all settings as a map
  Map<String, dynamic> getSettings() {
    final settings = _storage.read<Map<String, dynamic>>(AppConstants.storageKeySettings);
    return settings ?? {
      'streak': getCurrentStreak(),
      'focusSessionsToday': 0,
      'focusMinutesToday': 0,
    };
  }

  Future<void> updateSettings(Map<String, dynamic> settings) async {
    await _storage.write(AppConstants.storageKeySettings, settings);
  }

  Future<void> updateSetting(String key, dynamic value) async {
    final settings = getSettings();
    settings[key] = value;
    await updateSettings(settings);
  }

  // ==================== STATISTICS ====================
  
  // Get task completion statistics
  Map<String, dynamic> getTaskStats() {
    final tasks = getTasks();
    final completed =
        tasks.where((t) => t.status == TaskStatus.completed).length;
    final total = tasks.length;
    final rolledOver =
        tasks.where((t) => t.status == TaskStatus.rolledOver).length;

    return {
      'total': total,
      'completed': completed,
      'rolledOver': rolledOver,
      'completionRate': total > 0 ? completed / total : 0.0,
    };
  }

  // Get life area distribution
  Map<LifeArea, int> getLifeAreaDistribution() {
    final tasks = getTasks();
    final distribution = <LifeArea, int>{};

    for (final area in LifeArea.values) {
      distribution[area] = tasks.where((t) => t.lifeArea == area).length;
    }

    return distribution;
  }
}
