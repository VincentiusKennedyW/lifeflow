import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/goal_model.dart';
import '../../../data/models/habit_model.dart';
import '../../../data/models/reflection_model.dart';
import 'dart:math';

class HomeController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  // Observable state
  final RxString userName = ''.obs;
  final RxInt currentStreak = 0.obs;
  final RxList<Task> todayTasks = <Task>[].obs;
  final RxList<Task> overdueTasks = <Task>[].obs;
  final RxList<Habit> todayHabits = <Habit>[].obs;
  final RxList<Goal> activeGoals = <Goal>[].obs;
  final Rx<Reflection?> todayReflection = Rx<Reflection?>(null);
  final RxString motivationalMessage = ''.obs;
  final RxBool isLoading = true.obs;

  // Computed values
  int get completedTasksToday =>
      todayTasks.where((t) => t.status == TaskStatus.completed).length;
  
  int get totalTasksToday => todayTasks.length;
  
  double get todayProgress =>
      totalTasksToday > 0 ? completedTasksToday / totalTasksToday : 0.0;

  int get completedHabitsToday =>
      todayHabits.where((h) => h.isCompletedToday).length;
  
  int get totalHabitsToday => todayHabits.where((h) => h.isDueToday).length;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onReady() {
    super.onReady();
    _updateStreak();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    
    // Load user data
    userName.value = _storage.getUserName() ?? 'Friend';
    currentStreak.value = _storage.getCurrentStreak();
    
    // Load today's tasks
    final now = DateTime.now();
    final allTasks = _storage.getTasks();
    
    todayTasks.value = allTasks.where((task) {
      if (task.status == TaskStatus.completed || 
          task.status == TaskStatus.archived) {
        return false;
      }
      if (task.dueDate == null) return false;
      return task.dueDate!.year == now.year &&
          task.dueDate!.month == now.month &&
          task.dueDate!.day == now.day;
    }).toList()
      ..sort((a, b) => b.urgencyScore.compareTo(a.urgencyScore));

    // Load overdue tasks
    overdueTasks.value = allTasks.where((task) {
      if (task.status == TaskStatus.completed || 
          task.status == TaskStatus.archived) {
        return false;
      }
      return task.isOverdue;
    }).toList();

    // Load habits
    final allHabits = _storage.getHabits();
    todayHabits.value = allHabits.where((h) => h.isActive && h.isDueToday).toList();

    // Load active goals
    final allGoals = _storage.getGoals();
    activeGoals.value = allGoals.where((g) => g.isActive && !g.isCompleted).toList();

    // Load today's reflection
    todayReflection.value = _storage.getReflectionForDate(now);

    // Set motivational message
    _setMotivationalMessage();

    isLoading.value = false;
  }

  void _setMotivationalMessage() {
    final hour = DateTime.now().hour;
    List<String> messages;
    
    if (hour < 12) {
      messages = AppConstants.morningMessages;
    } else if (hour < 17) {
      messages = [
        "Keep the momentum going! 💪",
        "You're doing great today!",
        "Progress over perfection.",
        "One task at a time.",
        "Stay focused, stay strong!",
      ];
    } else {
      messages = [
        "Wrapping up the day nicely!",
        "Evening winds are calling for reflection.",
        "Great effort today!",
        "Time to review and recharge.",
        "Tomorrow is another opportunity.",
      ];
    }
    
    final random = Random();
    motivationalMessage.value = messages[random.nextInt(messages.length)];
  }

  void _updateStreak() {
    final lastActive = _storage.getLastActiveDate();
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month}-${now.day}';
    
    if (lastActive == null) {
      // First time user
      _storage.setCurrentStreak(1);
      _storage.setLastActiveDate(todayStr);
      currentStreak.value = 1;
    } else if (lastActive != todayStr) {
      // Check if yesterday
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayStr = '${yesterday.year}-${yesterday.month}-${yesterday.day}';
      
      if (lastActive == yesterdayStr) {
        // Continue streak
        final newStreak = currentStreak.value + 1;
        _storage.setCurrentStreak(newStreak);
        currentStreak.value = newStreak;
      } else {
        // Streak broken
        _storage.setCurrentStreak(1);
        currentStreak.value = 1;
      }
      _storage.setLastActiveDate(todayStr);
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  // Get task summary by life area
  Map<LifeArea, int> getTasksByLifeArea() {
    final distribution = <LifeArea, int>{};
    for (final area in LifeArea.values) {
      distribution[area] = todayTasks.where((t) => t.lifeArea == area).length;
    }
    return distribution;
  }

  // Get recommended focus task (highest urgency score)
  Task? get focusTask {
    if (todayTasks.isEmpty) return null;
    final pending = todayTasks.where((t) => t.status == TaskStatus.pending).toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => b.urgencyScore.compareTo(a.urgencyScore));
    return pending.first;
  }

  // Quick complete task
  Future<void> completeTask(Task task) async {
    final updatedTask = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );
    await _storage.updateTask(updatedTask);
    await loadData();
    
    // Show completion message
    final random = Random();
    Get.snackbar(
      '🎉 Well done!',
      AppConstants.completionMessages[
          random.nextInt(AppConstants.completionMessages.length)],
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Quick complete habit
  Future<void> completeHabit(Habit habit) async {
    final now = DateTime.now();
    final newCompletedDates = List<DateTime>.from(habit.completedDates)..add(now);
    
    // Calculate new streak
    int newStreak = habit.currentStreak;
    if (!habit.isCompletedToday) {
      newStreak++;
    }
    
    final updatedHabit = habit.copyWith(
      completedDates: newCompletedDates,
      currentStreak: newStreak,
      longestStreak: newStreak > habit.longestStreak ? newStreak : habit.longestStreak,
    );
    
    await _storage.updateHabit(updatedHabit);
    await loadData();
    
    Get.snackbar(
      '✨ Habit completed!',
      habit.streakStatus,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Refresh data
  @override
  Future<void> refresh() async {
    await loadData();
  }
}
