import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/client_model.dart';
import 'package:fitcheck/models/workout_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/screens/home/add_workout_screen.dart';
import 'package:fitcheck/screens/home/add_client_screen.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class ClientDetailsScreen extends StatefulWidget {
  final Client client;

  const ClientDetailsScreen({super.key, required this.client});

  @override
  State<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends State<ClientDetailsScreen> {
  late Future<List<Workout>> _workoutsFuture;
  late Client _currentClient;
  List<dynamic> _groupedList = [];

  @override
  void initState() {
    super.initState();
    _currentClient = widget.client;
    _refreshWorkouts();
  }

  void _refreshWorkouts() {
    setState(() {
      _workoutsFuture = DatabaseHelper.instance.getClientWorkouts(_currentClient.id!);
    });
  }

  void _refreshClientInfo() async {
    final updatedClient = await DatabaseHelper.instance.getClient(_currentClient.id!);
    if (updatedClient != null && mounted) {
      setState(() {
        _currentClient = updatedClient;
      });
    }
  }

  String _formatTimeRange(TimeOfDay start, TimeOfDay end) {
    final startStr = '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    final endStr = '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
    return '$startStr - $endStr';
  }

  void _deleteWorkout(int workoutId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Видалити тренування?'),
          content: const Text('Цю дію не можна скасувати.'),
          actions: [
            TextButton(
              child: const Text('Скасувати', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Видалити', style: TextStyle(color: Colors.white)),
              onPressed: () async {
                Navigator.of(context).pop();
                await DatabaseHelper.instance.deleteWorkout(workoutId);
                _refreshWorkouts();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Тренування видалено',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: Colors.redAccent.shade200,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteClient() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Видалити клієнта?'),
          content: const Text('Ви впевнені? Це видалить клієнта та ВСЮ його історію тренувань. Цю дію не можна скасувати.'),
          actions: [
            TextButton(
              child: const Text('Скасувати', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Видалити', style: TextStyle(color: Colors.white)),
              onPressed: () async {
                Navigator.of(context).pop();

                await DatabaseHelper.instance.deleteClient(_currentClient.id!);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Клієнта успішно видалено',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: Colors.redAccent.shade200,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );

                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }

  List<dynamic> _groupWorkoutsByMonth(List<Workout> workouts) {
    if (workouts.isEmpty) return [];

    workouts.sort((a, b) => a.date.compareTo(b.date));

    final Map<String, List<Workout>> grouped = {};
    final DateFormat formatter = DateFormat.yMMMM('uk');

    for (var workout in workouts) {
      final key = formatter.format(workout.date);
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(workout);
    }

    final List<dynamic> finalList = [];

    for (var key in grouped.keys) {
      finalList.add(key);
      finalList.addAll(grouped[key]!);
    }

    return finalList;
  }

  String _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return "Вік не вказано";
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return "$age років";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Профіль клієнта', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [

          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddClientScreen(
                    trainerId: _currentClient.trainerId,
                    client: _currentClient,
                  ),
                ),
              );

              if (result == true) {
                _refreshClientInfo();
              }
            },
          ),

          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: _deleteClient,
            tooltip: 'Видалити клієнта',
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddWorkoutScreen(clientId: _currentClient.id!),
            ),
          );
          if (result == true) {
            _refreshWorkouts();
          }
        },
        backgroundColor: AppColors.secondaryPurple,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Нове тренування", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: _currentClient.photoPath != null
                      ? FileImage(File(_currentClient.photoPath!))
                      : null,
                  child: _currentClient.photoPath == null
                      ? Text(
                    _currentClient.firstName.isNotEmpty ? _currentClient.firstName[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 32, color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                  )
                      : null,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_currentClient.firstName} ${_currentClient.lastName}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${_currentClient.gender == 'male' ? 'Чоловік' : 'Жінка'}, ${_calculateAge(_currentClient.birthDate)}",
                        style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      if (_currentClient.notes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _currentClient.notes,
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, fontStyle: FontStyle.italic),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1.5,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Row(
                    children: [
                      Icon(Icons.history, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Історія тренувань",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1.5,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: FutureBuilder<List<Workout>>(
              future: _workoutsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      "Тренувань ще не було",
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16),
                    ),
                  );
                }

                _groupedList = _groupWorkoutsByMonth(List.from(snapshot.data!));

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: _groupedList.length,
                  itemBuilder: (context, index) {
                    final item = _groupedList[index];

                    if (item is String) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 24, bottom: 12),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                            ),
                            child: Text(
                              item.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    final workout = item as Workout;
                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: AppColors.secondaryPurple.withOpacity(0.1), width: 1.0),
                      ),
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 3,
                      shadowColor: Colors.black.withOpacity(0.15),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryPurple.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.calendar_today, color: AppColors.secondaryPurple, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          DateFormat('dd MMMM yyyy', 'uk').format(workout.date),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                                        ),
                                        Text(
                                          _formatTimeRange(workout.startTime, workout.endTime),
                                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 22),
                                  onPressed: () => _deleteWorkout(workout.id!),
                                  tooltip: 'Видалити запис',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 8),

                            Text(
                              workout.description,
                              style: const TextStyle(fontSize: 15, color: Colors.black87),
                            ),

                            if (workout.notes != null && workout.notes!.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.comment, size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        workout.notes!,
                                        style: TextStyle(fontSize: 14, color: Colors.grey.shade800, fontStyle: FontStyle.italic),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}