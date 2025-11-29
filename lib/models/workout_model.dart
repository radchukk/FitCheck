import 'package:flutter/material.dart';

class Workout {
  final int? id;
  final int clientId;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String description;
  final String? notes;
  final bool isCompleted;

  final String difficulty;
  final String muscleGroup;

  Workout({
    this.id,
    required this.clientId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.description,
    this.notes,
    this.isCompleted = false,

    this.difficulty = 'Початковий',
    this.muscleGroup = 'Все тіло',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'date': date.toIso8601String(),
      'startTime': '${startTime.hour}:${startTime.minute}',
      'endTime': '${endTime.hour}:${endTime.minute}',
      'description': description,
      'notes': notes,
      'isCompleted': isCompleted ? 1 : 0,

      'difficulty': difficulty,
      'muscleGroup': muscleGroup,
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    TimeOfDay parseTime(String timeStr) {
      final parts = timeStr.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    return Workout(
      id: map['id'],
      clientId: map['clientId'],
      date: DateTime.parse(map['date']),
      startTime: map['startTime'] != null ? parseTime(map['startTime']) : const TimeOfDay(hour: 12, minute: 0),
      endTime: map['endTime'] != null ? parseTime(map['endTime']) : const TimeOfDay(hour: 13, minute: 0),
      description: map['description'],
      notes: map['notes'],
      isCompleted: map['isCompleted'] == 1,

      difficulty: map['difficulty'] ?? 'Початковий',
      muscleGroup: map['muscleGroup'] ?? 'Все тіло',
    );
  }
}