import '../../core/constants/app_constants.dart';

class Reflection {
  final String id;
  final DateTime date;
  final MoodLevel mood;
  final int energyLevel; // 1-5
  final String? gratitude; // What are you grateful for?
  final String? win; // What was your biggest win?
  final String? learned; // What did you learn?
  final String? improvement; // What could you improve?
  final String? freeform; // Free journaling space
  final List<String> tags;
  final Map<LifeArea, int> lifeAreaRatings; // Rate each life area 1-5

  Reflection({
    required this.id,
    required this.date,
    required this.mood,
    this.energyLevel = 3,
    this.gratitude,
    this.win,
    this.learned,
    this.improvement,
    this.freeform,
    this.tags = const [],
    this.lifeAreaRatings = const {},
  });

  // Check if this is today's reflection
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Calculate overall life balance score
  double get lifeBalanceScore {
    if (lifeAreaRatings.isEmpty) return 0.0;
    final total = lifeAreaRatings.values.reduce((a, b) => a + b);
    return total / (lifeAreaRatings.length * 5); // Normalize to 0-1
  }

  // Get weak areas that need attention
  List<LifeArea> get areasNeedingAttention {
    return lifeAreaRatings.entries
        .where((e) => e.value <= 2)
        .map((e) => e.key)
        .toList();
  }

  Reflection copyWith({
    String? id,
    DateTime? date,
    MoodLevel? mood,
    int? energyLevel,
    String? gratitude,
    String? win,
    String? learned,
    String? improvement,
    String? freeform,
    List<String>? tags,
    Map<LifeArea, int>? lifeAreaRatings,
  }) {
    return Reflection(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      energyLevel: energyLevel ?? this.energyLevel,
      gratitude: gratitude ?? this.gratitude,
      win: win ?? this.win,
      learned: learned ?? this.learned,
      improvement: improvement ?? this.improvement,
      freeform: freeform ?? this.freeform,
      tags: tags ?? this.tags,
      lifeAreaRatings: lifeAreaRatings ?? this.lifeAreaRatings,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood.index,
      'energyLevel': energyLevel,
      'gratitude': gratitude,
      'win': win,
      'learned': learned,
      'improvement': improvement,
      'freeform': freeform,
      'tags': tags,
      'lifeAreaRatings': lifeAreaRatings.map(
        (key, value) => MapEntry(key.index.toString(), value),
      ),
    };
  }

  factory Reflection.fromJson(Map<String, dynamic> json) {
    final ratingsJson = json['lifeAreaRatings'] as Map<String, dynamic>? ?? {};
    final ratings = <LifeArea, int>{};
    ratingsJson.forEach((key, value) {
      ratings[LifeArea.values[int.parse(key)]] = value as int;
    });

    return Reflection(
      id: json['id'],
      date: DateTime.parse(json['date']),
      mood: MoodLevel.values[json['mood']],
      energyLevel: json['energyLevel'] ?? 3,
      gratitude: json['gratitude'],
      win: json['win'],
      learned: json['learned'],
      improvement: json['improvement'],
      freeform: json['freeform'],
      tags: List<String>.from(json['tags'] ?? []),
      lifeAreaRatings: ratings,
    );
  }
}

// Weekly summary model
class WeeklySummary {
  final DateTime weekStart;
  final int tasksCompleted;
  final int tasksRolledOver;
  final int habitsCompleted;
  final double averageMood;
  final double averageEnergy;
  final Map<LifeArea, double> lifeAreaAverages;
  final List<String> topWins;

  WeeklySummary({
    required this.weekStart,
    required this.tasksCompleted,
    required this.tasksRolledOver,
    required this.habitsCompleted,
    required this.averageMood,
    required this.averageEnergy,
    required this.lifeAreaAverages,
    required this.topWins,
  });

  double get productivityScore {
    if (tasksCompleted + tasksRolledOver == 0) return 0.0;
    return tasksCompleted / (tasksCompleted + tasksRolledOver);
  }
}
