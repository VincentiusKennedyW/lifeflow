import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

enum FocusState { idle, focus, shortBreak, longBreak }

class FocusController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  
  // Timer settings (in minutes)
  final RxInt focusDuration = 25.obs;
  final RxInt shortBreakDuration = 5.obs;
  final RxInt longBreakDuration = 15.obs;
  final RxInt sessionsUntilLongBreak = 4.obs;

  // Timer state
  final Rx<FocusState> state = FocusState.idle.obs;
  final RxInt remainingSeconds = 0.obs;
  final RxInt completedSessions = 0.obs;
  final RxInt totalFocusMinutesToday = 0.obs;
  final RxBool isRunning = false.obs;
  
  Timer? _timer;

  // Selected task for focus
  final Rx<String?> selectedTaskId = Rx<String?>(null);
  final Rx<String?> selectedTaskTitle = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    _loadStats();
    remainingSeconds.value = focusDuration.value * 60;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _loadStats() {
    final settings = _storage.getSettings();
    totalFocusMinutesToday.value = settings['focusMinutesToday'] ?? 0;
    completedSessions.value = settings['focusSessionsToday'] ?? 0;
    
    // Reset if it's a new day
    final lastFocusDate = settings['lastFocusDate'];
    if (lastFocusDate != null) {
      final last = DateTime.parse(lastFocusDate);
      final now = DateTime.now();
      if (last.day != now.day || last.month != now.month || last.year != now.year) {
        totalFocusMinutesToday.value = 0;
        completedSessions.value = 0;
      }
    }
  }

  void startFocus() {
    state.value = FocusState.focus;
    remainingSeconds.value = focusDuration.value * 60;
    _startTimer();
  }

  void startShortBreak() {
    state.value = FocusState.shortBreak;
    remainingSeconds.value = shortBreakDuration.value * 60;
    _startTimer();
  }

  void startLongBreak() {
    state.value = FocusState.longBreak;
    remainingSeconds.value = longBreakDuration.value * 60;
    _startTimer();
  }

  void _startTimer() {
    isRunning.value = true;
    _timer?.cancel();
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        _onTimerComplete();
      }
    });
  }

  void pauseTimer() {
    isRunning.value = false;
    _timer?.cancel();
  }

  void resumeTimer() {
    if (remainingSeconds.value > 0) {
      _startTimer();
    }
  }

  void resetTimer() {
    _timer?.cancel();
    isRunning.value = false;
    state.value = FocusState.idle;
    remainingSeconds.value = focusDuration.value * 60;
  }

  void _onTimerComplete() {
    _timer?.cancel();
    isRunning.value = false;

    if (state.value == FocusState.focus) {
      // Completed a focus session
      completedSessions.value++;
      totalFocusMinutesToday.value += focusDuration.value;
      _saveStats();

      // Determine next break type
      if (completedSessions.value % sessionsUntilLongBreak.value == 0) {
        Get.snackbar(
          '🎉 Great work!',
          'Time for a long break. You\'ve earned it!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
        state.value = FocusState.longBreak;
        remainingSeconds.value = longBreakDuration.value * 60;
      } else {
        Get.snackbar(
          '✅ Session complete!',
          'Take a short break to recharge.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
        state.value = FocusState.shortBreak;
        remainingSeconds.value = shortBreakDuration.value * 60;
      }
    } else {
      // Completed a break
      Get.snackbar(
        '⏰ Break over!',
        'Ready to get back to work?',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
      state.value = FocusState.idle;
      remainingSeconds.value = focusDuration.value * 60;
    }
  }

  void _saveStats() async {
    final settings = _storage.getSettings();
    settings['focusMinutesToday'] = totalFocusMinutesToday.value;
    settings['focusSessionsToday'] = completedSessions.value;
    settings['lastFocusDate'] = DateTime.now().toIso8601String();
    await _storage.updateSettings(settings);
  }

  void selectTask(String taskId, String taskTitle) {
    selectedTaskId.value = taskId;
    selectedTaskTitle.value = taskTitle;
  }

  void clearSelectedTask() {
    selectedTaskId.value = null;
    selectedTaskTitle.value = null;
  }

  // Format time as MM:SS
  String get formattedTime {
    final minutes = (remainingSeconds.value ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds.value % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // Progress for circular indicator (0.0 to 1.0)
  double get progress {
    int totalSeconds;
    switch (state.value) {
      case FocusState.focus:
        totalSeconds = focusDuration.value * 60;
        break;
      case FocusState.shortBreak:
        totalSeconds = shortBreakDuration.value * 60;
        break;
      case FocusState.longBreak:
        totalSeconds = longBreakDuration.value * 60;
        break;
      case FocusState.idle:
        totalSeconds = focusDuration.value * 60;
    }
    return 1 - (remainingSeconds.value / totalSeconds);
  }

  String get stateLabel {
    switch (state.value) {
      case FocusState.focus:
        return 'Focus Time';
      case FocusState.shortBreak:
        return 'Short Break';
      case FocusState.longBreak:
        return 'Long Break';
      case FocusState.idle:
        return 'Ready to Focus';
    }
  }

  Color get stateColor {
    switch (state.value) {
      case FocusState.focus:
        return AppColors.primary;
      case FocusState.shortBreak:
        return AppColors.success;
      case FocusState.longBreak:
        return AppColors.hobbies;
      case FocusState.idle:
        return AppColors.primary;
    }
  }
}

// Import app colors
class AppColors {
  static const primary = Color(0xFF6366F1);
  static const success = Color(0xFF10B981);
  static const hobbies = Color(0xFFF59E0B);
}
