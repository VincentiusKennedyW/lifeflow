import '../../core/constants/app_constants.dart';

class Goal {
  final String id;
  final String title;
  final String? description;
  final LifeArea lifeArea;
  final GoalTimeframe timeframe;
  final DateTime createdAt;
  final DateTime? targetDate;
  final DateTime? completedAt;
  final double progress; // 0.0 to 1.0
  final List<String> milestones;
  final List<String> completedMilestones;
  final String? parentGoalId; // For nested goals (e.g., weekly goal under monthly)
  final bool isActive;
  final String? motivation; // Why is this goal important?
  final String? reward; // What reward when completed?

  Goal({
    required this.id,
    required this.title,
    this.description,
    required this.lifeArea,
    required this.timeframe,
    required this.createdAt,
    this.targetDate,
    this.completedAt,
    this.progress = 0.0,
    this.milestones = const [],
    this.completedMilestones = const [],
    this.parentGoalId,
    this.isActive = true,
    this.motivation,
    this.reward,
  });

  bool get isCompleted => completedAt != null || progress >= 1.0;

  bool get isOverdue {
    if (targetDate == null) return false;
    if (isCompleted) return false;
    return DateTime.now().isAfter(targetDate!);
  }

  double get milestoneProgress {
    if (milestones.isEmpty) return progress;
    return completedMilestones.length / milestones.length;
  }

  // Get days remaining until target date
  int? get daysRemaining {
    if (targetDate == null) return null;
    return targetDate!.difference(DateTime.now()).inDays;
  }

  // Get a human-readable timeframe description
  String get timeframeDescription {
    switch (timeframe) {
      case GoalTimeframe.daily:
        return 'Today';
      case GoalTimeframe.weekly:
        return 'This week';
      case GoalTimeframe.monthly:
        return 'This month';
      case GoalTimeframe.quarterly:
        return 'This quarter';
      case GoalTimeframe.yearly:
        return 'This year';
      case GoalTimeframe.lifeGoal:
        return 'Life goal';
    }
  }

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    LifeArea? lifeArea,
    GoalTimeframe? timeframe,
    DateTime? createdAt,
    DateTime? targetDate,
    DateTime? completedAt,
    double? progress,
    List<String>? milestones,
    List<String>? completedMilestones,
    String? parentGoalId,
    bool? isActive,
    String? motivation,
    String? reward,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      lifeArea: lifeArea ?? this.lifeArea,
      timeframe: timeframe ?? this.timeframe,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
      completedAt: completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
      milestones: milestones ?? this.milestones,
      completedMilestones: completedMilestones ?? this.completedMilestones,
      parentGoalId: parentGoalId ?? this.parentGoalId,
      isActive: isActive ?? this.isActive,
      motivation: motivation ?? this.motivation,
      reward: reward ?? this.reward,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'lifeArea': lifeArea.index,
      'timeframe': timeframe.index,
      'createdAt': createdAt.toIso8601String(),
      'targetDate': targetDate?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'progress': progress,
      'milestones': milestones,
      'completedMilestones': completedMilestones,
      'parentGoalId': parentGoalId,
      'isActive': isActive,
      'motivation': motivation,
      'reward': reward,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      lifeArea: LifeArea.values[json['lifeArea']],
      timeframe: GoalTimeframe.values[json['timeframe']],
      createdAt: DateTime.parse(json['createdAt']),
      targetDate:
          json['targetDate'] != null ? DateTime.parse(json['targetDate']) : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      progress: (json['progress'] ?? 0.0).toDouble(),
      milestones: List<String>.from(json['milestones'] ?? []),
      completedMilestones: List<String>.from(json['completedMilestones'] ?? []),
      parentGoalId: json['parentGoalId'],
      isActive: json['isActive'] ?? true,
      motivation: json['motivation'],
      reward: json['reward'],
    );
  }
}
