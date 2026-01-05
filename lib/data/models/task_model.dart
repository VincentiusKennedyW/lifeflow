import '../../core/constants/app_constants.dart';

class Task {
  final String id;
  final String title;
  final String? description;
  final LifeArea lifeArea;
  final TaskPriority priority;
  final EnergyLevel energyLevel;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final int rolloverCount; // How many times this task has been moved
  final String? parentGoalId; // Link to a goal if this task contributes to it
  final int estimatedMinutes; // Estimated time to complete
  final List<String> tags;
  final bool isRecurring;
  final String? recurringPattern; // daily, weekly, etc.

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.lifeArea,
    required this.priority,
    required this.energyLevel,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.rolloverCount = 0,
    this.parentGoalId,
    this.estimatedMinutes = 30,
    this.tags = const [],
    this.isRecurring = false,
    this.recurringPattern,
  });

  // Calculate urgency score based on various factors
  double get urgencyScore {
    double score = priority.weight * 10.0;
    
    // Add points for how overdue the task is
    if (dueDate != null) {
      final now = DateTime.now();
      final daysUntilDue = dueDate!.difference(now).inDays;
      
      if (daysUntilDue < 0) {
        // Overdue: add more urgency
        score += (daysUntilDue.abs() * 5);
      } else if (daysUntilDue == 0) {
        // Due today
        score += 20;
      } else if (daysUntilDue <= 3) {
        // Due soon
        score += (10 - daysUntilDue * 2);
      }
    }
    
    // Add points for rollover count (tasks that keep getting pushed should get priority)
    score += rolloverCount * 3;
    
    return score;
  }

  // Check if task is overdue
  bool get isOverdue {
    if (dueDate == null) return false;
    if (status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  // Check if task is due today
  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  // Check if task has been rolled over too many times
  bool get needsAttention {
    return rolloverCount >= 3;
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    LifeArea? lifeArea,
    TaskPriority? priority,
    EnergyLevel? energyLevel,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? completedAt,
    int? rolloverCount,
    String? parentGoalId,
    int? estimatedMinutes,
    List<String>? tags,
    bool? isRecurring,
    String? recurringPattern,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      lifeArea: lifeArea ?? this.lifeArea,
      priority: priority ?? this.priority,
      energyLevel: energyLevel ?? this.energyLevel,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      rolloverCount: rolloverCount ?? this.rolloverCount,
      parentGoalId: parentGoalId ?? this.parentGoalId,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPattern: recurringPattern ?? this.recurringPattern,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'lifeArea': lifeArea.index,
      'priority': priority.index,
      'energyLevel': energyLevel.index,
      'status': status.index,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'rolloverCount': rolloverCount,
      'parentGoalId': parentGoalId,
      'estimatedMinutes': estimatedMinutes,
      'tags': tags,
      'isRecurring': isRecurring,
      'recurringPattern': recurringPattern,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      lifeArea: LifeArea.values[json['lifeArea']],
      priority: TaskPriority.values[json['priority']],
      energyLevel: EnergyLevel.values[json['energyLevel']],
      status: TaskStatus.values[json['status']],
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      rolloverCount: json['rolloverCount'] ?? 0,
      parentGoalId: json['parentGoalId'],
      estimatedMinutes: json['estimatedMinutes'] ?? 30,
      tags: List<String>.from(json['tags'] ?? []),
      isRecurring: json['isRecurring'] ?? false,
      recurringPattern: json['recurringPattern'],
    );
  }
}
