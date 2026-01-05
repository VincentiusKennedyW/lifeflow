import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';

class AnalyticsController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  // Observable state
  final RxBool isLoading = false.obs;
  final RxInt selectedPeriod = 7.obs; // days

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    // Data is loaded reactively from storage
    isLoading.value = false;
  }

  // Task Statistics
  Map<String, dynamic> get taskStats {
    final tasks = _storage.getTasks();
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: selectedPeriod.value));

    final periodTasks = tasks.where((t) => 
        t.createdAt.isAfter(startDate)).toList();

    final completed = periodTasks.where((t) => 
        t.status == TaskStatus.completed).length;
    final totalRollover = periodTasks.fold<int>(
        0, (sum, t) => sum + t.rolloverCount);

    return {
      'total': periodTasks.length,
      'completed': completed,
      'completionRate': periodTasks.isEmpty 
          ? 0.0 
          : completed / periodTasks.length,
      'rolledOver': totalRollover,
    };
  }

  // Tasks by Life Area
  Map<LifeArea, int> get tasksByLifeArea {
    final tasks = _storage.getTasks();
    final distribution = <LifeArea, int>{};
    
    for (final area in LifeArea.values) {
      distribution[area] = tasks.where((t) => t.lifeArea == area).length;
    }
    
    return distribution;
  }

  // Habit Statistics
  Map<String, dynamic> get habitStats {
    final habits = _storage.getHabits();
    
    int totalStreak = 0;
    int longestStreak = 0;
    double avgCompletionRate = 0;

    for (final habit in habits) {
      totalStreak += habit.currentStreak;
      if (habit.currentStreak > longestStreak) {
        longestStreak = habit.currentStreak;
      }
      avgCompletionRate += habit.completionRate;
    }

    if (habits.isNotEmpty) {
      avgCompletionRate /= habits.length;
    }

    return {
      'totalHabits': habits.length,
      'activeStreaks': totalStreak,
      'longestStreak': longestStreak,
      'avgCompletionRate': avgCompletionRate,
    };
  }

  // Weekly completion data for chart
  List<Map<String, dynamic>> get weeklyCompletionData {
    final tasks = _storage.getTasks();
    final habits = _storage.getHabits();
    final now = DateTime.now();
    final data = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      // Count completed tasks for this day
      final completedTasks = tasks.where((t) =>
          t.completedAt != null &&
          t.completedAt!.isAfter(dayStart) &&
          t.completedAt!.isBefore(dayEnd)).length;

      // Count completed habits for this day
      int completedHabits = 0;
      for (final habit in habits) {
        if (habit.completedDates.any((d) =>
            d.year == date.year &&
            d.month == date.month &&
            d.day == date.day)) {
          completedHabits++;
        }
      }

      data.add({
        'date': date,
        'day': _getDayAbbr(date.weekday),
        'tasks': completedTasks,
        'habits': completedHabits,
      });
    }

    return data;
  }

  String _getDayAbbr(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  // Goal Statistics
  Map<String, dynamic> get goalStats {
    final goals = _storage.getGoals();
    final activeGoals = goals.where((g) => g.isActive && !g.isCompleted).toList();
    final completedGoals = goals.where((g) => g.isCompleted).toList();

    double avgProgress = 0;
    if (activeGoals.isNotEmpty) {
      avgProgress = activeGoals.fold<double>(0, (sum, g) => sum + g.progress) /
          activeGoals.length;
    }

    return {
      'total': goals.length,
      'active': activeGoals.length,
      'completed': completedGoals.length,
      'avgProgress': avgProgress,
    };
  }

  // Mood trend data
  List<Map<String, dynamic>> get moodTrendData {
    final reflections = _storage.getReflections();
    final now = DateTime.now();
    final data = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final reflection = reflections.firstWhereOrNull((r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day);

      data.add({
        'date': date,
        'day': _getDayAbbr(date.weekday),
        'mood': reflection?.mood.index ?? -1,
        'energy': reflection?.energyLevel ?? -1,
        'hasData': reflection != null,
      });
    }

    return data;
  }

  // Life balance scores
  Map<LifeArea, double> get lifeBalanceScores {
    final reflections = _storage.getReflections();
    final scores = <LifeArea, List<int>>{};
    
    for (final area in LifeArea.values) {
      scores[area] = [];
    }

    // Get last 7 reflections
    final recentReflections = reflections.take(7);
    
    for (final reflection in recentReflections) {
      reflection.lifeAreaRatings.forEach((area, rating) {
        scores[area]!.add(rating);
      });
    }

    final avgScores = <LifeArea, double>{};
    for (final entry in scores.entries) {
      if (entry.value.isNotEmpty) {
        avgScores[entry.key] = 
            entry.value.reduce((a, b) => a + b) / entry.value.length;
      } else {
        avgScores[entry.key] = 0;
      }
    }

    return avgScores;
  }

  // Focus statistics
  Map<String, dynamic> get focusStats {
    final settings = _storage.getSettings();
    return {
      'sessionsToday': settings['focusSessionsToday'] ?? 0,
      'minutesToday': settings['focusMinutesToday'] ?? 0,
    };
  }

  // Productivity score (composite metric)
  double get productivityScore {
    final taskCompletion = taskStats['completionRate'] as double;
    final habitCompletion = habitStats['avgCompletionRate'] as double;
    final goalProgress = goalStats['avgProgress'] as double;

    // Weighted average
    return (taskCompletion * 0.4 + habitCompletion * 0.3 + goalProgress * 0.3);
  }

  // Streaks summary
  Map<String, int> get streaksSummary {
    final habits = _storage.getHabits();
    final reflections = _storage.getReflections();
    final settings = _storage.getSettings();

    int reflectionStreak = 0;
    DateTime checkDate = DateTime.now();
    
    for (final reflection in reflections) {
      if (reflection.date.year == checkDate.year &&
          reflection.date.month == checkDate.month &&
          reflection.date.day == checkDate.day) {
        reflectionStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return {
      'dailyStreak': settings['streak'] ?? 0,
      'reflectionStreak': reflectionStreak,
      'longestHabitStreak': habits.isEmpty 
          ? 0 
          : habits.map((h) => h.currentStreak).reduce((a, b) => a > b ? a : b),
    };
  }
}

// Import needed classes
class TaskStatus {
  static const completed = 'completed';
}
