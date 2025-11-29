class WorkoutTemplate {
  final int? id;
  final String title;
  final String description;
  final String muscleGroup;
  final String difficulty;
  final int durationMinutes;

  WorkoutTemplate({
    this.id,
    required this.title,
    required this.description,
    required this.muscleGroup,
    required this.difficulty,
    required this.durationMinutes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'muscleGroup': muscleGroup,
      'difficulty': difficulty,
      'durationMinutes': durationMinutes,
    };
  }

  factory WorkoutTemplate.fromMap(Map<String, dynamic> map) {
    return WorkoutTemplate(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      muscleGroup: map['muscleGroup'],
      difficulty: map['difficulty'],
      durationMinutes: map['durationMinutes'],
    );
  }
}