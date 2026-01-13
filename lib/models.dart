enum HabitUnit {
  liters,
  amount,
  minutes,
  pages,
  kilometers,
  hours,
  calories,
}

class Habit {
  final String id;
  final String name;
  final String emoji;
  final String color;
  final double goalValue;
  final HabitUnit unit;
  final List<String> days;


  final DateTime createdAt;
  final DateTime? archivedAt;

  Map<String, double> history;

  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.goalValue,
    required this.unit,
    required this.days,
    required this.createdAt,
    this.archivedAt,
    Map<String, double>? history,
  }) : history = history ?? {};
}