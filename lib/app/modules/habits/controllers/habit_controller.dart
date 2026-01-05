import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/habit_model.dart';

class HabitController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final Uuid _uuid = const Uuid();

  // Observable state
  final RxList<Habit> allHabits = <Habit>[].obs;
  final RxList<Habit> todayHabits = <Habit>[].obs;
  final Rx<LifeArea?> selectedLifeArea = Rx<LifeArea?>(null);
  final RxBool isLoading = false.obs;

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rx<LifeArea> formLifeArea = LifeArea.health.obs;
  final Rx<HabitFrequency> formFrequency = HabitFrequency.daily.obs;
  final RxList<int> formCustomDays = <int>[].obs;
  final Rx<TimeOfDay?> formReminderTime = Rx<TimeOfDay?>(null);
  final RxString formIcon = '✨'.obs;

  @override
  void onInit() {
    super.onInit();
    loadHabits();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> loadHabits() async {
    isLoading.value = true;
    allHabits.value = _storage.getHabits();
    _filterTodayHabits();
    isLoading.value = false;
  }

  void _filterTodayHabits() {
    todayHabits.value = allHabits
        .where((h) => h.isActive && h.isDueToday)
        .toList()
      ..sort((a, b) {
        // Incomplete first
        if (a.isCompletedToday != b.isCompletedToday) {
          return a.isCompletedToday ? 1 : -1;
        }
        // Then by streak
        return b.currentStreak.compareTo(a.currentStreak);
      });
  }

  // Create a new habit
  Future<Habit> createHabit() async {
    final habit = Habit(
      id: _uuid.v4(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
      lifeArea: formLifeArea.value,
      frequency: formFrequency.value,
      customDays: formCustomDays.toList(),
      createdAt: DateTime.now(),
      reminderTime: formReminderTime.value != null
          ? '${formReminderTime.value!.hour}:${formReminderTime.value!.minute}'
          : null,
      icon: formIcon.value,
    );

    await _storage.addHabit(habit);
    await loadHabits();
    _clearForm();

    // Schedule reminder if set
    if (formReminderTime.value != null) {
      await NotificationService.scheduleHabitReminder(
        habitId: habit.id,
        habitTitle: habit.title,
        hour: formReminderTime.value!.hour,
        minute: formReminderTime.value!.minute,
      );
    }

    return habit;
  }

  // Complete a habit for today
  Future<void> completeHabit(Habit habit) async {
    if (habit.isCompletedToday) return;

    final now = DateTime.now();
    final newCompletedDates = List<DateTime>.from(habit.completedDates)..add(now);

    // Calculate streak
    int newStreak = _calculateStreak(habit, newCompletedDates);

    final updatedHabit = habit.copyWith(
      completedDates: newCompletedDates,
      currentStreak: newStreak,
      longestStreak:
          newStreak > habit.longestStreak ? newStreak : habit.longestStreak,
    );

    await _storage.updateHabit(updatedHabit);
    await loadHabits();

    // Show celebration for milestones
    if (newStreak == 7 || newStreak == 30 || newStreak == 100 || newStreak % 50 == 0) {
      Get.snackbar(
        '🎉 Streak Milestone!',
        '$newStreak day streak on "${habit.title}"!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      Get.snackbar(
        '${habit.icon ?? "✅"} Habit done!',
        habit.streakStatus,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // Uncomplete a habit (undo)
  Future<void> uncompleteHabit(Habit habit) async {
    final now = DateTime.now();
    final newCompletedDates = habit.completedDates
        .where((d) =>
            !(d.year == now.year && d.month == now.month && d.day == now.day))
        .toList();

    int newStreak = _calculateStreak(habit, newCompletedDates);

    final updatedHabit = habit.copyWith(
      completedDates: newCompletedDates,
      currentStreak: newStreak,
    );

    await _storage.updateHabit(updatedHabit);
    await loadHabits();
  }

  int _calculateStreak(Habit habit, List<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;

    // Sort dates descending
    final sortedDates = completedDates.toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime checkDate = DateTime.now();

    for (final date in sortedDates) {
      // Check if this date matches or is the previous expected date
      if (_isSameDay(date, checkDate)) {
        streak++;
        // Move to previous day based on frequency
        checkDate = _getPreviousDueDate(habit, checkDate);
      } else if (date.isBefore(checkDate)) {
        // Gap in streak
        break;
      }
    }

    return streak;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _getPreviousDueDate(Habit habit, DateTime from) {
    DateTime check = from.subtract(const Duration(days: 1));
    
    // For daily habits, previous day
    if (habit.frequency == HabitFrequency.daily) {
      return check;
    }
    
    // For other frequencies, find the previous due date
    for (int i = 0; i < 7; i++) {
      final weekday = check.weekday;
      bool isDue = false;
      
      switch (habit.frequency) {
        case HabitFrequency.daily:
          isDue = true;
          break;
        case HabitFrequency.weekdays:
          isDue = weekday <= 5;
          break;
        case HabitFrequency.weekends:
          isDue = weekday >= 6;
          break;
        case HabitFrequency.custom:
          isDue = habit.customDays.contains(weekday);
          break;
      }
      
      if (isDue) return check;
      check = check.subtract(const Duration(days: 1));
    }
    
    return from.subtract(const Duration(days: 1));
  }

  // Update habit
  Future<void> updateHabit(Habit habit) async {
    await _storage.updateHabit(habit);
    await loadHabits();
  }

  // Delete habit
  Future<void> deleteHabit(String habitId) async {
    await _storage.deleteHabit(habitId);
    await NotificationService.cancelNotification(habitId.hashCode);
    await loadHabits();
  }

  // Toggle habit active state
  Future<void> toggleHabitActive(Habit habit) async {
    final updatedHabit = habit.copyWith(isActive: !habit.isActive);
    await updateHabit(updatedHabit);
  }

  // Clear form
  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    formLifeArea.value = LifeArea.health;
    formFrequency.value = HabitFrequency.daily;
    formCustomDays.clear();
    formReminderTime.value = null;
    formIcon.value = '✨';
  }

  // Toggle custom day
  void toggleCustomDay(int day) {
    if (formCustomDays.contains(day)) {
      formCustomDays.remove(day);
    } else {
      formCustomDays.add(day);
    }
  }

  // Get statistics
  Map<String, dynamic> getStats() {
    final totalHabits = allHabits.where((h) => h.isActive).length;
    final completedToday = todayHabits.where((h) => h.isCompletedToday).length;
    final dueToday = todayHabits.length;
    
    final totalCompletions = allHabits.fold<int>(
        0, (sum, h) => sum + h.completedDates.length);
    
    final longestStreak = allHabits.fold<int>(
        0, (max, h) => h.longestStreak > max ? h.longestStreak : max);

    final avgCompletionRate = allHabits.isEmpty
        ? 0.0
        : allHabits.fold<double>(0.0, (sum, h) => sum + h.completionRate) /
            allHabits.length;

    return {
      'totalHabits': totalHabits,
      'completedToday': completedToday,
      'dueToday': dueToday,
      'todayProgress': dueToday > 0 ? completedToday / dueToday : 0.0,
      'totalCompletions': totalCompletions,
      'longestStreak': longestStreak,
      'avgCompletionRate': avgCompletionRate,
    };
  }

  // Get habits by life area
  Map<LifeArea, List<Habit>> getHabitsByLifeArea() {
    final grouped = <LifeArea, List<Habit>>{};
    for (final area in LifeArea.values) {
      grouped[area] = allHabits.where((h) => h.lifeArea == area && h.isActive).toList();
    }
    return grouped;
  }

  // Get habit completion data for the last N days (for charts)
  List<Map<String, dynamic>> getCompletionHistory(int days) {
    final history = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      int completed = 0;
      int total = 0;

      for (final habit in allHabits) {
        if (!habit.isActive) continue;
        if (habit.createdAt.isAfter(date)) continue;

        // Check if habit was due on this date
        bool wasDue = false;
        final weekday = date.weekday;
        
        switch (habit.frequency) {
          case HabitFrequency.daily:
            wasDue = true;
            break;
          case HabitFrequency.weekdays:
            wasDue = weekday <= 5;
            break;
          case HabitFrequency.weekends:
            wasDue = weekday >= 6;
            break;
          case HabitFrequency.custom:
            wasDue = habit.customDays.contains(weekday);
            break;
        }

        if (wasDue) {
          total++;
          if (habit.completedDates.any((d) =>
              d.year == date.year &&
              d.month == date.month &&
              d.day == date.day)) {
            completed++;
          }
        }
      }

      history.add({
        'date': date,
        'completed': completed,
        'total': total,
        'rate': total > 0 ? completed / total : 0.0,
      });
    }

    return history;
  }
}
