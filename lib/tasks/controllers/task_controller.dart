import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart' show AppColors;
import '../../../data/models/task_model.dart';

class TaskController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final Uuid _uuid = const Uuid();

  // Observable state
  final RxList<Task> allTasks = <Task>[].obs;
  final RxList<Task> filteredTasks = <Task>[].obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<LifeArea?> selectedLifeArea = Rx<LifeArea?>(null);
  final Rx<TaskPriority?> selectedPriority = Rx<TaskPriority?>(null);
  final RxBool showCompleted = false.obs;
  final RxBool isLoading = false.obs;

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rx<LifeArea> formLifeArea = LifeArea.personal.obs;
  final Rx<TaskPriority> formPriority = TaskPriority.medium.obs;
  final Rx<EnergyLevel> formEnergyLevel = EnergyLevel.medium.obs;
  final Rx<DateTime?> formDueDate = Rx<DateTime?>(null);
  final RxInt formEstimatedMinutes = 30.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();

    // React to filter changes
    ever(selectedDate, (_) => _applyFilters());
    ever(selectedLifeArea, (_) => _applyFilters());
    ever(selectedPriority, (_) => _applyFilters());
    ever(showCompleted, (_) => _applyFilters());
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> loadTasks() async {
    isLoading.value = true;
    allTasks.value = _storage.getTasks();
    _applyFilters();
    isLoading.value = false;
  }

  void _applyFilters() {
    var tasks = allTasks.toList();

    // Filter by date
    tasks = tasks.where((task) {
      if (task.dueDate == null) return true;
      return task.dueDate!.year == selectedDate.value.year &&
          task.dueDate!.month == selectedDate.value.month &&
          task.dueDate!.day == selectedDate.value.day;
    }).toList();

    // Filter by life area
    if (selectedLifeArea.value != null) {
      tasks = tasks.where((t) => t.lifeArea == selectedLifeArea.value).toList();
    }

    // Filter by priority
    if (selectedPriority.value != null) {
      tasks = tasks.where((t) => t.priority == selectedPriority.value).toList();
    }

    // Filter completed
    if (!showCompleted.value) {
      tasks = tasks
          .where((t) =>
              t.status != TaskStatus.completed &&
              t.status != TaskStatus.archived)
          .toList();
    }

    // Sort by urgency score
    tasks.sort((a, b) => b.urgencyScore.compareTo(a.urgencyScore));

    filteredTasks.value = tasks;
  }

  // Create a new task
  Future<Task> createTask() async {
    final task = Task(
      id: _uuid.v4(),
      title: titleController.text.trim(),
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
      lifeArea: formLifeArea.value,
      priority: formPriority.value,
      energyLevel: formEnergyLevel.value,
      createdAt: DateTime.now(),
      dueDate: formDueDate.value ?? DateTime.now(),
      estimatedMinutes: formEstimatedMinutes.value,
    );

    await _storage.addTask(task);
    await loadTasks();
    _clearForm();

    // Schedule reminder if due date is in the future
    if (task.dueDate != null && task.dueDate!.isAfter(DateTime.now())) {
      final reminderTime = task.dueDate!.subtract(const Duration(hours: 1));
      if (reminderTime.isAfter(DateTime.now())) {
        await NotificationService.scheduleTaskReminder(
          taskId: task.id,
          taskTitle: task.title,
          reminderTime: reminderTime,
        );
      }
    }

    return task;
  }

  // Update an existing task
  Future<void> updateTask(Task task) async {
    await _storage.updateTask(task);
    await loadTasks();
  }

  // Complete a task
  Future<void> completeTask(Task task) async {
    final updatedTask = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );
    await updateTask(updatedTask);

    // Show celebration
    final random = Random();
    Get.snackbar(
      '🎉 Task Completed!',
      AppConstants.completionMessages[
          random.nextInt(AppConstants.completionMessages.length)],
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success.withOpacity(0.9),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // Rollover a task to the next day
  Future<void> rolloverTask(Task task) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final newDueDate = DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      task.dueDate?.hour ?? 9,
      task.dueDate?.minute ?? 0,
    );

    final updatedTask = task.copyWith(
      dueDate: newDueDate,
      rolloverCount: task.rolloverCount + 1,
      status: TaskStatus.pending,
    );
    await updateTask(updatedTask);

    // Show supportive message
    final random = Random();
    Get.snackbar(
      '📅 Moved to tomorrow',
      AppConstants.rolloverMessages[
          random.nextInt(AppConstants.rolloverMessages.length)],
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // Smart rollover - redistribute tasks based on priority and capacity
  Future<void> smartRollover() async {
    final now = DateTime.now();
    final overdueTasks = allTasks
        .where((t) =>
            t.isOverdue &&
            t.status != TaskStatus.completed &&
            t.status != TaskStatus.archived)
        .toList();

    if (overdueTasks.isEmpty) {
      Get.snackbar(
        '✨ All caught up!',
        'No overdue tasks to reschedule.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Sort by priority (urgent first)
    overdueTasks.sort((a, b) => b.priority.weight.compareTo(a.priority.weight));

    // Distribute tasks over the next 7 days
    const maxTasksPerDay = AppConstants.maxDailyTasks;
    const daysAhead = 7;
    final taskDistribution = <int, int>{};

    for (int i = 0; i < daysAhead; i++) {
      taskDistribution[i] = 0;
    }

    // Count existing tasks for each day
    for (final task in allTasks) {
      if (task.status == TaskStatus.completed ||
          task.status == TaskStatus.archived) {
        continue;
      }
      if (task.dueDate == null) continue;

      final daysFromNow = task.dueDate!.difference(now).inDays;
      if (daysFromNow >= 0 && daysFromNow < daysAhead) {
        taskDistribution[daysFromNow] =
            (taskDistribution[daysFromNow] ?? 0) + 1;
      }
    }

    // Assign overdue tasks
    for (final task in overdueTasks) {
      int bestDay = 0;
      int lowestCount = maxTasksPerDay + 1;

      // Find the day with most availability, respecting priority
      for (int day = 0; day < daysAhead; day++) {
        final count = taskDistribution[day] ?? 0;
        if (count < lowestCount && count < maxTasksPerDay) {
          // Urgent tasks should be scheduled sooner
          if (task.priority == TaskPriority.urgent && day <= 1) {
            bestDay = day;
            lowestCount = count;
            break;
          } else if (task.priority == TaskPriority.high && day <= 3) {
            bestDay = day;
            lowestCount = count;
          } else if (count < lowestCount) {
            bestDay = day;
            lowestCount = count;
          }
        }
      }

      // Update task
      final newDate = now.add(Duration(days: bestDay));
      final updatedTask = task.copyWith(
        dueDate: DateTime(
          newDate.year,
          newDate.month,
          newDate.day,
          9,
          0,
        ),
        rolloverCount: task.rolloverCount + 1,
      );
      await _storage.updateTask(updatedTask);
      taskDistribution[bestDay] = (taskDistribution[bestDay] ?? 0) + 1;
    }

    await loadTasks();

    Get.snackbar(
      '✨ Tasks redistributed!',
      '${overdueTasks.length} tasks spread across the next $daysAhead days.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary.withOpacity(0.9),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _storage.deleteTask(taskId);
    await NotificationService.cancelNotification(taskId.hashCode);
    await loadTasks();
  }

  // Archive a task (remove without completing)
  Future<void> archiveTask(Task task) async {
    final updatedTask = task.copyWith(status: TaskStatus.archived);
    await updateTask(updatedTask);
  }

  // Clear form
  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    formLifeArea.value = LifeArea.personal;
    formPriority.value = TaskPriority.medium;
    formEnergyLevel.value = EnergyLevel.medium;
    formDueDate.value = null;
    formEstimatedMinutes.value = 30;
  }

  // Reset form for editing
  void setupFormForEdit(Task task) {
    titleController.text = task.title;
    descriptionController.text = task.description ?? '';
    formLifeArea.value = task.lifeArea;
    formPriority.value = task.priority;
    formEnergyLevel.value = task.energyLevel;
    formDueDate.value = task.dueDate;
    formEstimatedMinutes.value = task.estimatedMinutes;
  }

  // Get statistics
  Map<String, dynamic> getStats() {
    final completed =
        allTasks.where((t) => t.status == TaskStatus.completed).length;
    final total = allTasks.length;
    final overdue = allTasks.where((t) => t.isOverdue).length;
    final rolledOver = allTasks.fold<int>(0, (sum, t) => sum + t.rolloverCount);

    return {
      'completed': completed,
      'total': total,
      'overdue': overdue,
      'totalRollovers': rolledOver,
      'completionRate': total > 0 ? completed / total : 0.0,
    };
  }

  // Get tasks grouped by life area
  Map<LifeArea, List<Task>> getTasksByLifeArea() {
    final grouped = <LifeArea, List<Task>>{};
    for (final area in LifeArea.values) {
      grouped[area] = filteredTasks.where((t) => t.lifeArea == area).toList();
    }
    return grouped;
  }
}
