import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/reflection_model.dart';
import 'dart:math';

class ReflectionController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final Uuid _uuid = const Uuid();

  // Observable state
  final RxList<Reflection> allReflections = <Reflection>[].obs;
  final Rx<Reflection?> todayReflection = Rx<Reflection?>(null);
  final RxBool isLoading = false.obs;
  final RxString currentPrompt = ''.obs;

  // Form state
  final Rx<MoodLevel> formMood = MoodLevel.okay.obs;
  final RxInt formEnergyLevel = 3.obs;
  final gratitudeController = TextEditingController();
  final winController = TextEditingController();
  final learnedController = TextEditingController();
  final improvementController = TextEditingController();
  final freeformController = TextEditingController();
  final RxMap<LifeArea, int> formLifeAreaRatings = <LifeArea, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadReflections();
    _setRandomPrompt();
  }

  @override
  void onClose() {
    gratitudeController.dispose();
    winController.dispose();
    learnedController.dispose();
    improvementController.dispose();
    freeformController.dispose();
    super.onClose();
  }

  Future<void> loadReflections() async {
    isLoading.value = true;
    allReflections.value = _storage.getReflections()
      ..sort((a, b) => b.date.compareTo(a.date));
    
    // Check for today's reflection
    final now = DateTime.now();
    todayReflection.value = _storage.getReflectionForDate(now);
    
    // If we have today's reflection, populate the form
    if (todayReflection.value != null) {
      _populateFormFromReflection(todayReflection.value!);
    }
    
    isLoading.value = false;
  }

  void _setRandomPrompt() {
    final random = Random();
    currentPrompt.value = AppConstants.eveningReflectionPrompts[
        random.nextInt(AppConstants.eveningReflectionPrompts.length)];
  }

  void _populateFormFromReflection(Reflection reflection) {
    formMood.value = reflection.mood;
    formEnergyLevel.value = reflection.energyLevel;
    gratitudeController.text = reflection.gratitude ?? '';
    winController.text = reflection.win ?? '';
    learnedController.text = reflection.learned ?? '';
    improvementController.text = reflection.improvement ?? '';
    freeformController.text = reflection.freeform ?? '';
    formLifeAreaRatings.value = Map.from(reflection.lifeAreaRatings);
  }

  // Create or update today's reflection
  Future<Reflection> saveReflection() async {
    final now = DateTime.now();
    final existingReflection = _storage.getReflectionForDate(now);

    final reflection = Reflection(
      id: existingReflection?.id ?? _uuid.v4(),
      date: now,
      mood: formMood.value,
      energyLevel: formEnergyLevel.value,
      gratitude: gratitudeController.text.trim().isEmpty
          ? null
          : gratitudeController.text.trim(),
      win: winController.text.trim().isEmpty
          ? null
          : winController.text.trim(),
      learned: learnedController.text.trim().isEmpty
          ? null
          : learnedController.text.trim(),
      improvement: improvementController.text.trim().isEmpty
          ? null
          : improvementController.text.trim(),
      freeform: freeformController.text.trim().isEmpty
          ? null
          : freeformController.text.trim(),
      lifeAreaRatings: Map.from(formLifeAreaRatings),
    );

    if (existingReflection != null) {
      await _storage.updateReflection(reflection);
    } else {
      await _storage.addReflection(reflection);
    }

    await loadReflections();

    Get.snackbar(
      '📝 Reflection saved!',
      'Great job taking time to reflect today.',
      snackPosition: SnackPosition.BOTTOM,
    );

    return reflection;
  }

  // Set life area rating
  void setLifeAreaRating(LifeArea area, int rating) {
    formLifeAreaRatings[area] = rating.clamp(1, 5);
  }

  // Get weekly mood trend
  List<Map<String, dynamic>> getWeeklyMoodTrend() {
    final now = DateTime.now();
    final trend = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final reflection = allReflections.firstWhereOrNull((r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day);

      trend.add({
        'date': date,
        'mood': reflection?.mood,
        'energy': reflection?.energyLevel,
        'hasReflection': reflection != null,
      });
    }

    return trend;
  }

  // Get life area trends over time
  Map<LifeArea, List<int>> getLifeAreaTrends(int days) {
    final trends = <LifeArea, List<int>>{};
    final now = DateTime.now();

    for (final area in LifeArea.values) {
      trends[area] = [];
    }

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final reflection = allReflections.firstWhereOrNull((r) =>
          r.date.year == date.year &&
          r.date.month == date.month &&
          r.date.day == date.day);

      for (final area in LifeArea.values) {
        final rating = reflection?.lifeAreaRatings[area];
        if (rating != null) {
          trends[area]!.add(rating);
        }
      }
    }

    return trends;
  }

  // Get average mood for a period
  double getAverageMood(int days) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    
    final relevantReflections = allReflections
        .where((r) => r.date.isAfter(startDate))
        .toList();

    if (relevantReflections.isEmpty) return 0.0;

    final sum = relevantReflections.fold<int>(
        0, (sum, r) => sum + r.mood.index);
    return sum / relevantReflections.length;
  }

  // Get areas needing attention (consistently low ratings)
  List<LifeArea> getAreasNeedingAttention() {
    final areaScores = <LifeArea, List<int>>{};
    
    for (final area in LifeArea.values) {
      areaScores[area] = [];
    }

    // Look at last 7 reflections
    final recentReflections = allReflections.take(7);
    
    for (final reflection in recentReflections) {
      reflection.lifeAreaRatings.forEach((area, rating) {
        areaScores[area]!.add(rating);
      });
    }

    return areaScores.entries
        .where((entry) {
          if (entry.value.isEmpty) return false;
          final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
          return avg <= 2.5;
        })
        .map((e) => e.key)
        .toList();
  }

  // Get reflection streak
  int getReflectionStreak() {
    if (allReflections.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();

    // Check if we've done today's reflection
    if (todayReflection.value == null) {
      // Start checking from yesterday
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    for (final reflection in allReflections) {
      if (reflection.date.year == checkDate.year &&
          reflection.date.month == checkDate.month &&
          reflection.date.day == checkDate.day) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (reflection.date.isBefore(checkDate)) {
        break;
      }
    }

    return streak;
  }

  // Get weekly summary
  WeeklySummary? getWeeklySummary() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    final weekReflections = allReflections.where((r) =>
        r.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
        r.date.isBefore(now.add(const Duration(days: 1)))).toList();

    if (weekReflections.isEmpty) return null;

    // Calculate averages
    final avgMood = weekReflections.fold<double>(
            0, (sum, r) => sum + r.mood.index) / weekReflections.length;
    final avgEnergy = weekReflections.fold<double>(
            0, (sum, r) => sum + r.energyLevel) / weekReflections.length;

    // Calculate life area averages
    final lifeAreaAverages = <LifeArea, double>{};
    for (final area in LifeArea.values) {
      final ratings = weekReflections
          .where((r) => r.lifeAreaRatings.containsKey(area))
          .map((r) => r.lifeAreaRatings[area]!)
          .toList();
      if (ratings.isNotEmpty) {
        lifeAreaAverages[area] = ratings.reduce((a, b) => a + b) / ratings.length;
      }
    }

    // Collect wins
    final wins = weekReflections
        .where((r) => r.win != null && r.win!.isNotEmpty)
        .map((r) => r.win!)
        .toList();

    // Get task stats from storage
    final tasks = _storage.getTasks();
    final weekTasks = tasks.where((t) =>
        t.createdAt.isAfter(weekStart) &&
        t.createdAt.isBefore(now.add(const Duration(days: 1)))).toList();
    
    final completed = weekTasks.where((t) => t.status == TaskStatus.completed).length;
    final rolledOver = weekTasks.fold<int>(0, (sum, t) => sum + t.rolloverCount);

    // Get habit completions
    final habits = _storage.getHabits();
    int habitCompletions = 0;
    for (final habit in habits) {
      habitCompletions += habit.completedDates
          .where((d) =>
              d.isAfter(weekStart) &&
              d.isBefore(now.add(const Duration(days: 1))))
          .length;
    }

    return WeeklySummary(
      weekStart: weekStart,
      tasksCompleted: completed,
      tasksRolledOver: rolledOver,
      habitsCompleted: habitCompletions,
      averageMood: avgMood,
      averageEnergy: avgEnergy,
      lifeAreaAverages: lifeAreaAverages,
      topWins: wins.take(3).toList(),
    );
  }

  // Clear form
  void clearForm() {
    formMood.value = MoodLevel.okay;
    formEnergyLevel.value = 3;
    gratitudeController.clear();
    winController.clear();
    learnedController.clear();
    improvementController.clear();
    freeformController.clear();
    formLifeAreaRatings.clear();
  }

  // Get statistics
  Map<String, dynamic> getStats() {
    return {
      'totalReflections': allReflections.length,
      'streak': getReflectionStreak(),
      'averageMood': getAverageMood(30),
      'areasNeedingAttention': getAreasNeedingAttention(),
      'hasReflectedToday': todayReflection.value != null,
    };
  }
}

// Import from other models
class TaskStatus {
  static const completed = 'completed';
}
