import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class Habit {
  final String id;
  final String title;
  final String? description;
  final LifeArea lifeArea;
  final HabitFrequency frequency;
  final List<int> customDays; // 1-7 for Monday-Sunday if frequency is custom
  final DateTime createdAt;
  final int currentStreak;
  final int longestStreak;
  final List<DateTime> completedDates;
  final bool isActive;
  final String? reminderTime; // Time of day for reminder
  final String? icon; // Custom icon/emoji for the habit
  final Color? color; // Custom color

  Habit({
    required this.id,
    required this.title,
    this.description,
    required this.lifeArea,
    required this.frequency,
    this.customDays = const [],
    required this.createdAt,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.completedDates = const [],
    this.isActive = true,
    this.reminderTime,
    this.icon,
    this.color,
  });

  // Check if habit was completed today
  bool get isCompletedToday {
    final now = DateTime.now();
    return completedDates.any((date) =>
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day);
  }

  // Check if habit should be done today based on frequency
  bool get isDueToday {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday

    switch (frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekdays:
        return weekday <= 5;
      case HabitFrequency.weekends:
        return weekday >= 6;
      case HabitFrequency.custom:
        return customDays.contains(weekday);
    }
  }

  // Get completion rate for the last 30 days
  double get completionRate {
    final now = DateTime.now();
    
    int totalDueDays = 0;
    int completedDays = 0;
    
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      if (_shouldHaveCompletedOn(date)) {
        totalDueDays++;
        if (completedDates.any((d) =>
            d.year == date.year &&
            d.month == date.month &&
            d.day == date.day)) {
          completedDays++;
        }
      }
    }
    
    return totalDueDays > 0 ? completedDays / totalDueDays : 0.0;
  }

  bool _shouldHaveCompletedOn(DateTime date) {
    final weekday = date.weekday;
    switch (frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekdays:
        return weekday <= 5;
      case HabitFrequency.weekends:
        return weekday >= 6;
      case HabitFrequency.custom:
        return customDays.contains(weekday);
    }
  }

  // Get streak status text
  String get streakStatus {
    if (currentStreak == 0) {
      return 'Start your streak!';
    } else if (currentStreak == 1) {
      return '1 day streak';
    } else {
      return '$currentStreak day streak 🔥';
    }
  }

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    LifeArea? lifeArea,
    HabitFrequency? frequency,
    List<int>? customDays,
    DateTime? createdAt,
    int? currentStreak,
    int? longestStreak,
    List<DateTime>? completedDates,
    bool? isActive,
    String? reminderTime,
    String? icon,
    Color? color,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      lifeArea: lifeArea ?? this.lifeArea,
      frequency: frequency ?? this.frequency,
      customDays: customDays ?? this.customDays,
      createdAt: createdAt ?? this.createdAt,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      completedDates: completedDates ?? this.completedDates,
      isActive: isActive ?? this.isActive,
      reminderTime: reminderTime ?? this.reminderTime,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'lifeArea': lifeArea.index,
      'frequency': frequency.index,
      'customDays': customDays,
      'createdAt': createdAt.toIso8601String(),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'completedDates':
          completedDates.map((d) => d.toIso8601String()).toList(),
      'isActive': isActive,
      'reminderTime': reminderTime,
      'icon': icon,
      'color': color?.value,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      lifeArea: LifeArea.values[json['lifeArea']],
      frequency: HabitFrequency.values[json['frequency']],
      customDays: List<int>.from(json['customDays'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      completedDates: (json['completedDates'] as List?)
              ?.map((d) => DateTime.parse(d))
              .toList() ??
          [],
      isActive: json['isActive'] ?? true,
      reminderTime: json['reminderTime'],
      icon: json['icon'],
      color: json['color'] != null ? Color(json['color']) : null,
    );
  }
}
