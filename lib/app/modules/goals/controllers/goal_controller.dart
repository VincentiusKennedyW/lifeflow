import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/goal_model.dart';

class GoalController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final Uuid _uuid = const Uuid();

  // Observable state
  final RxList<Goal> allGoals = <Goal>[].obs;
  final RxList<Goal> filteredGoals = <Goal>[].obs;
  final Rx<GoalTimeframe?> selectedTimeframe = Rx<GoalTimeframe?>(null);
  final Rx<LifeArea?> selectedLifeArea = Rx<LifeArea?>(null);
  final RxBool showCompleted = false.obs;
  final RxBool isLoading = false.obs;

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final motivationController = TextEditingController();
  final rewardController = TextEditingController();
  final Rx<LifeArea> formLifeArea = LifeArea.growth.obs;
  final Rx<GoalTimeframe> formTimeframe = GoalTimeframe.monthly.obs;
  final Rx<DateTime?> formTargetDate = Rx<DateTime?>(null);
  final RxList<String> formMilestones = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadGoals();

    ever(selectedTimeframe, (_) => _applyFilters());
    ever(selectedLifeArea, (_) => _applyFilters());
    ever(showCompleted, (_) => _applyFilters());
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    motivationController.dispose();
    rewardController.dispose();
    super.onClose();
  }

  Future<void> loadGoals() async {
    isLoading.value = true;
    allGoals.value = _storage.getGoals();
    _applyFilters();
    isLoading.value = false;
  }

  void _applyFilters() {
    var goals = allGoals.toList();

    if (selectedTimeframe.value != null) {
      goals = goals.where((g) => g.timeframe == selectedTimeframe.value).toList();
    }

    if (selectedLifeArea.value != null) {
      goals = goals.where((g) => g.lifeArea == selectedLifeArea.value).toList();
    }

    if (!showCompleted.value) {
      goals = goals.where((g) => !g.isCompleted).toList();
    }

    // Sort: active first, then by target date
    goals.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.targetDate == null) return 1;
      if (b.targetDate == null) return -1;
      return a.targetDate!.compareTo(b.targetDate!);
    });

    filteredGoals.value = goals;
  }

  // Create a new goal
  Future<Goal> createGoal() async {
    final goal = Goal(
      id: _uuid.v4(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
      lifeArea: formLifeArea.value,
      timeframe: formTimeframe.value,
      createdAt: DateTime.now(),
      targetDate: formTargetDate.value ?? _getDefaultTargetDate(),
      milestones: formMilestones.toList(),
      motivation: motivationController.text.trim().isEmpty
          ? null
          : motivationController.text.trim(),
      reward: rewardController.text.trim().isEmpty
          ? null
          : rewardController.text.trim(),
    );

    await _storage.addGoal(goal);
    await loadGoals();
    _clearForm();

    return goal;
  }

  DateTime _getDefaultTargetDate() {
    final now = DateTime.now();
    switch (formTimeframe.value) {
      case GoalTimeframe.daily:
        return now;
      case GoalTimeframe.weekly:
        return now.add(const Duration(days: 7));
      case GoalTimeframe.monthly:
        return DateTime(now.year, now.month + 1, now.day);
      case GoalTimeframe.quarterly:
        return DateTime(now.year, now.month + 3, now.day);
      case GoalTimeframe.yearly:
        return DateTime(now.year + 1, now.month, now.day);
      case GoalTimeframe.lifeGoal:
        return DateTime(now.year + 5, now.month, now.day);
    }
  }

  // Update goal progress
  Future<void> updateProgress(Goal goal, double progress) async {
    final updatedGoal = goal.copyWith(
      progress: progress.clamp(0.0, 1.0),
      completedAt: progress >= 1.0 ? DateTime.now() : null,
    );
    await _storage.updateGoal(updatedGoal);
    await loadGoals();

    if (progress >= 1.0) {
      Get.snackbar(
        '🎯 Goal Achieved!',
        'Congratulations on completing "${goal.title}"!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Complete a milestone
  Future<void> completeMilestone(Goal goal, String milestone) async {
    final completedMilestones = List<String>.from(goal.completedMilestones);
    if (!completedMilestones.contains(milestone)) {
      completedMilestones.add(milestone);
    }

    final progress = goal.milestones.isEmpty
        ? goal.progress
        : completedMilestones.length / goal.milestones.length;

    final updatedGoal = goal.copyWith(
      completedMilestones: completedMilestones,
      progress: progress,
      completedAt: progress >= 1.0 ? DateTime.now() : null,
    );

    await _storage.updateGoal(updatedGoal);
    await loadGoals();

    Get.snackbar(
      '✅ Milestone completed!',
      '${completedMilestones.length}/${goal.milestones.length} milestones done.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Uncomplete a milestone
  Future<void> uncompleteMilestone(Goal goal, String milestone) async {
    final completedMilestones = List<String>.from(goal.completedMilestones);
    completedMilestones.remove(milestone);

    final progress = goal.milestones.isEmpty
        ? goal.progress
        : completedMilestones.length / goal.milestones.length;

    final updatedGoal = goal.copyWith(
      completedMilestones: completedMilestones,
      progress: progress,
      completedAt: null,
    );

    await _storage.updateGoal(updatedGoal);
    await loadGoals();
  }

  // Update goal
  Future<void> updateGoal(Goal goal) async {
    await _storage.updateGoal(goal);
    await loadGoals();
  }

  // Delete goal
  Future<void> deleteGoal(String goalId) async {
    await _storage.deleteGoal(goalId);
    await loadGoals();
  }

  // Archive goal
  Future<void> archiveGoal(Goal goal) async {
    final updatedGoal = goal.copyWith(isActive: false);
    await updateGoal(updatedGoal);
  }

  // Add milestone to form
  void addMilestoneToForm(String milestone) {
    if (milestone.trim().isNotEmpty) {
      formMilestones.add(milestone.trim());
    }
  }

  // Remove milestone from form
  void removeMilestoneFromForm(int index) {
    formMilestones.removeAt(index);
  }

  // Clear form
  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    motivationController.clear();
    rewardController.clear();
    formLifeArea.value = LifeArea.growth;
    formTimeframe.value = GoalTimeframe.monthly;
    formTargetDate.value = null;
    formMilestones.clear();
  }

  // Get goals by timeframe
  List<Goal> getGoalsByTimeframe(GoalTimeframe timeframe) {
    return allGoals.where((g) => g.timeframe == timeframe && g.isActive).toList();
  }

  // Get life goals
  List<Goal> get lifeGoals =>
      allGoals.where((g) => g.timeframe == GoalTimeframe.lifeGoal && g.isActive).toList();

  // Get this week's goals
  List<Goal> get weeklyGoals =>
      allGoals.where((g) => g.timeframe == GoalTimeframe.weekly && g.isActive).toList();

  // Get this month's goals
  List<Goal> get monthlyGoals =>
      allGoals.where((g) => g.timeframe == GoalTimeframe.monthly && g.isActive).toList();

  // Calculate overall goal progress
  double get overallProgress {
    final activeGoals = allGoals.where((g) => g.isActive).toList();
    if (activeGoals.isEmpty) return 0.0;
    return activeGoals.fold<double>(0.0, (sum, g) => sum + g.progress) /
        activeGoals.length;
  }

  // Get goals needing attention (overdue or low progress)
  List<Goal> get goalsNeedingAttention {
    return allGoals.where((g) {
      if (!g.isActive || g.isCompleted) return false;
      if (g.isOverdue) return true;
      
      // Check if progress is behind schedule
      if (g.targetDate != null) {
        final totalDays = g.targetDate!.difference(g.createdAt).inDays;
        final daysElapsed = DateTime.now().difference(g.createdAt).inDays;
        final expectedProgress = totalDays > 0 ? daysElapsed / totalDays : 0.0;
        return g.progress < expectedProgress * 0.8; // 20% behind
      }
      return false;
    }).toList();
  }
}
