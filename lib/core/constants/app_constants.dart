import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Life Areas - Different aspects of life to balance
enum LifeArea {
  work,
  personal,
  health,
  relationships,
  hobbies,
  growth,
}

extension LifeAreaExtension on LifeArea {
  String get label {
    switch (this) {
      case LifeArea.work:
        return 'Work';
      case LifeArea.personal:
        return 'Personal';
      case LifeArea.health:
        return 'Health';
      case LifeArea.relationships:
        return 'Relationships';
      case LifeArea.hobbies:
        return 'Hobbies';
      case LifeArea.growth:
        return 'Growth';
    }
  }

  String get emoji {
    switch (this) {
      case LifeArea.work:
        return '💼';
      case LifeArea.personal:
        return '✨';
      case LifeArea.health:
        return '💪';
      case LifeArea.relationships:
        return '❤️';
      case LifeArea.hobbies:
        return '🎨';
      case LifeArea.growth:
        return '🌱';
    }
  }

  Color get color {
    switch (this) {
      case LifeArea.work:
        return AppColors.work;
      case LifeArea.personal:
        return AppColors.personal;
      case LifeArea.health:
        return AppColors.health;
      case LifeArea.relationships:
        return AppColors.relationships;
      case LifeArea.hobbies:
        return AppColors.hobbies;
      case LifeArea.growth:
        return AppColors.growth;
    }
  }

  IconData get icon {
    switch (this) {
      case LifeArea.work:
        return Icons.work_outline_rounded;
      case LifeArea.personal:
        return Icons.person_outline_rounded;
      case LifeArea.health:
        return Icons.favorite_outline_rounded;
      case LifeArea.relationships:
        return Icons.people_outline_rounded;
      case LifeArea.hobbies:
        return Icons.palette_outlined;
      case LifeArea.growth:
        return Icons.trending_up_rounded;
    }
  }
}

// Task Priority levels
enum TaskPriority {
  urgent, // Must do today, critical
  high, // Important, should do soon
  medium, // Can wait a bit
  low, // Nice to have, flexible
}

extension TaskPriorityExtension on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.urgent:
        return 'Urgent';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.urgent:
        return AppColors.priorityUrgent;
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  int get weight {
    switch (this) {
      case TaskPriority.urgent:
        return 4;
      case TaskPriority.high:
        return 3;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 1;
    }
  }
}

// Energy levels for tasks
enum EnergyLevel {
  high, // Requires focus and energy
  medium, // Moderate effort
  low, // Can do when tired
}

extension EnergyLevelExtension on EnergyLevel {
  String get label {
    switch (this) {
      case EnergyLevel.high:
        return 'High Energy';
      case EnergyLevel.medium:
        return 'Medium Energy';
      case EnergyLevel.low:
        return 'Low Energy';
    }
  }

  String get description {
    switch (this) {
      case EnergyLevel.high:
        return 'Requires deep focus';
      case EnergyLevel.medium:
        return 'Moderate effort needed';
      case EnergyLevel.low:
        return 'Can do when tired';
    }
  }

  Color get color {
    switch (this) {
      case EnergyLevel.high:
        return AppColors.energyHigh;
      case EnergyLevel.medium:
        return AppColors.energyMedium;
      case EnergyLevel.low:
        return AppColors.energyLow;
    }
  }

  IconData get icon {
    switch (this) {
      case EnergyLevel.high:
        return Icons.bolt_rounded;
      case EnergyLevel.medium:
        return Icons.electric_bolt_outlined;
      case EnergyLevel.low:
        return Icons.battery_3_bar_rounded;
    }
  }
}

// Task Status
enum TaskStatus {
  pending,
  inProgress,
  completed,
  rolledOver, // Moved to next day
  archived, // Removed without completing
}

extension TaskStatusExtension on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.rolledOver:
        return 'Rolled Over';
      case TaskStatus.archived:
        return 'Archived';
    }
  }
}

// Goal timeframes
enum GoalTimeframe {
  daily,
  weekly,
  monthly,
  quarterly,
  yearly,
  lifeGoal,
}

extension GoalTimeframeExtension on GoalTimeframe {
  String get label {
    switch (this) {
      case GoalTimeframe.daily:
        return 'Daily';
      case GoalTimeframe.weekly:
        return 'Weekly';
      case GoalTimeframe.monthly:
        return 'Monthly';
      case GoalTimeframe.quarterly:
        return 'Quarterly';
      case GoalTimeframe.yearly:
        return 'Yearly';
      case GoalTimeframe.lifeGoal:
        return 'Life Goal';
    }
  }

  String get emoji {
    switch (this) {
      case GoalTimeframe.daily:
        return '📅';
      case GoalTimeframe.weekly:
        return '📆';
      case GoalTimeframe.monthly:
        return '🗓️';
      case GoalTimeframe.quarterly:
        return '📊';
      case GoalTimeframe.yearly:
        return '🎯';
      case GoalTimeframe.lifeGoal:
        return '⭐';
    }
  }
}

// Habit frequency
enum HabitFrequency {
  daily,
  weekdays,
  weekends,
  custom,
}

extension HabitFrequencyExtension on HabitFrequency {
  String get label {
    switch (this) {
      case HabitFrequency.daily:
        return 'Every day';
      case HabitFrequency.weekdays:
        return 'Weekdays';
      case HabitFrequency.weekends:
        return 'Weekends';
      case HabitFrequency.custom:
        return 'Custom';
    }
  }
}

// Mood levels for reflection
enum MoodLevel {
  great,
  good,
  okay,
  low,
  struggling,
}

extension MoodLevelExtension on MoodLevel {
  String get label {
    switch (this) {
      case MoodLevel.great:
        return 'Great';
      case MoodLevel.good:
        return 'Good';
      case MoodLevel.okay:
        return 'Okay';
      case MoodLevel.low:
        return 'Low';
      case MoodLevel.struggling:
        return 'Struggling';
    }
  }

  String get emoji {
    switch (this) {
      case MoodLevel.great:
        return '😄';
      case MoodLevel.good:
        return '🙂';
      case MoodLevel.okay:
        return '😐';
      case MoodLevel.low:
        return '😔';
      case MoodLevel.struggling:
        return '😢';
    }
  }

  Color get color {
    switch (this) {
      case MoodLevel.great:
        return AppColors.success;
      case MoodLevel.good:
        return AppColors.health;
      case MoodLevel.okay:
        return AppColors.warning;
      case MoodLevel.low:
        return AppColors.hobbies;
      case MoodLevel.struggling:
        return AppColors.error;
    }
  }
}

// App constants
class AppConstants {
  // Storage keys
  static const String storageKeyTasks = 'tasks';
  static const String storageKeyGoals = 'goals';
  static const String storageKeyHabits = 'habits';
  static const String storageKeyReflections = 'reflections';
  static const String storageKeySettings = 'settings';
  static const String storageKeyOnboarded = 'onboarded';
  static const String storageKeyUserName = 'user_name';
  static const String storageKeyStreak = 'streak';
  static const String storageKeyLastActiveDate = 'last_active_date';
  
  // Default values
  static const int maxDailyTasks = 7; // Recommended max tasks per day
  static const int focusSessionMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
  
  // Motivational messages
  static const List<String> morningMessages = [
    "Good morning! What will you accomplish today?",
    "Rise and shine! Today is full of possibilities.",
    "A new day, a fresh start. Let's make it count!",
    "Your future self will thank you for starting now.",
    "Small steps lead to big changes. Let's begin!",
  ];
  
  static const List<String> completionMessages = [
    "Awesome job! Keep the momentum going! 🎉",
    "One down, you're on fire! 🔥",
    "Progress, not perfection. Well done! ✨",
    "You're crushing it today! 💪",
    "Another win in the books! 📚",
  ];
  
  static const List<String> rolloverMessages = [
    "It's okay! Tomorrow is a fresh opportunity.",
    "Rest is productive too. You'll tackle this soon.",
    "Progress isn't always linear. Keep going!",
    "Every day is a new chance. No pressure!",
    "Life happens. What matters is you keep trying.",
  ];
  
  static const List<String> eveningReflectionPrompts = [
    "What was your biggest win today?",
    "What did you learn about yourself today?",
    "What are you grateful for right now?",
    "How did you take care of yourself today?",
    "What would you do differently tomorrow?",
  ];
}
