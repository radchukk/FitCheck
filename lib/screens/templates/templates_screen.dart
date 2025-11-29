import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/workout_template_model.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/screens/home/add_workout_screen.dart';
import 'package:fitcheck/screens/templates/add_edit_template_screen.dart';

const _kAppBarTitleStyle = TextStyle(
  fontWeight: FontWeight.w900,
  fontSize: 28,
  color: Colors.white,
  letterSpacing: 1.5,
  shadows: [
    Shadow(offset: Offset(0, 2), blurRadius: 4.0, color: Colors.black12),
  ],
);

class TemplatesScreen extends StatefulWidget {
  final User trainer;

  const TemplatesScreen({super.key, required this.trainer});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  late Future<List<WorkoutTemplate>> _templatesFuture;

  String _selectedDifficultyFilter = 'Усі рівні';
  String _selectedGroupFilter = 'Усі групи';

  final List<String> _difficultyOptions = ['Усі рівні', 'Початковий', 'Середній', 'Високий'];
  final List<String> _groupOptions = ['Усі групи', 'Все тіло', 'Ноги', 'Спина', 'Кардіо', 'Груди', 'Руки', 'Прес'];

  @override
  void initState() {
    super.initState();
    _refreshTemplates();
  }

  void _refreshTemplates() {
    setState(() {
      _templatesFuture = DatabaseHelper.instance.getTemplates();
    });
  }

  IconData _getIconForMuscleGroup(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'все тіло':
        return Icons.accessibility_new;
      case 'ноги':
        return Icons.directions_walk;
      case 'кардіо':
        return Icons.favorite;
      case 'спина':
        return Icons.transfer_within_a_station;
      case 'груди':
        return Icons.shield;
      case 'прес':
        return Icons.grid_view;
      default:
        return Icons.fitness_center;
    }
  }

  Color _getColorForDifficulty(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'початковий':
        return AppColors.primaryGreen.shade600;
      case 'середній':
        return AppColors.secondaryPurple.shade400;
      case 'високий':
        return Colors.red.shade400;
      default:
        return Colors.grey;
    }
  }

  List<WorkoutTemplate> _filterTemplates(List<WorkoutTemplate> templates) {
    return templates.where((template) {
      final matchesDifficulty = _selectedDifficultyFilter == 'Усі рівні' ||
          template.difficulty == _selectedDifficultyFilter;
      final matchesGroup = _selectedGroupFilter == 'Усі групи' ||
          template.muscleGroup == _selectedGroupFilter;
      return matchesDifficulty && matchesGroup;
    }).toList();
  }

  void _deleteTemplate(int templateId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Видалити шаблон?'),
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
                await DatabaseHelper.instance.deleteTemplate(templateId);
                _refreshTemplates();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Шаблон видалено',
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

  void _showClientSelector(WorkoutTemplate template) async {
    final clients = await DatabaseHelper.instance.getClients(widget.trainer.id!);

    if (!mounted) return;

    if (clients.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Спочатку додайте хоча б одного клієнта!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.secondaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("Оберіть клієнта", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.secondaryPurple,
                      child: Text(client.firstName[0], style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text('${client.firstName} ${client.lastName}'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddWorkoutScreen(
                            clientId: client.id!,
                            initialDescription: "${template.title}\n\n${template.description}",
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterDropdown({
    required String currentValue,
    required List<String> options,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondaryPurple.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.secondaryPurple),
          style: TextStyle(color: AppColors.primaryGreen.shade900, fontWeight: FontWeight.bold, fontSize: 16),

          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: value == currentValue
                    ? const TextStyle(color: AppColors.secondaryPurple, fontWeight: FontWeight.bold)
                    : TextStyle(color: AppColors.primaryGreen.shade800),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'БІБЛІОТЕКА ТРЕНУВАНЬ',
          style: _kAppBarTitleStyle,
        ),
        centerTitle: false,

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(8.0),
          child: Container(
            margin: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 8.0),
            height: 3.0,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditTemplateScreen(),
            ),
          );

          if (result == true) {
            _refreshTemplates();
          }
        },
        backgroundColor: AppColors.secondaryPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterDropdown(
                    currentValue: _selectedDifficultyFilter,
                    options: _difficultyOptions,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedDifficultyFilter = newValue!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildFilterDropdown(
                    currentValue: _selectedGroupFilter,
                    options: _groupOptions,
                    onChanged: (newValue) {
                      setState(() {
                        _selectedGroupFilter = newValue!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: FutureBuilder<List<WorkoutTemplate>>(
              future: _templatesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                }

                final templates = snapshot.data ?? [];
                final filteredTemplates = _filterTemplates(templates);

                if (filteredTemplates.isEmpty) {
                  return Center(
                    child: Text(
                      'Шаблонів за цими фільтрами не знайдено.',
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(

                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: filteredTemplates.length,
                  itemBuilder: (context, index) {
                    final template = filteredTemplates[index];
                    final color = _getColorForDifficulty(template.difficulty);

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                      shadowColor: Colors.black.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    template.title,
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryGreen.shade900),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.grey, size: 20),
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AddEditTemplateScreen(template: template),
                                          ),
                                        );
                                        if (result == true) {
                                          _refreshTemplates();
                                        }
                                      },
                                    ),

                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                      onPressed: () => _deleteTemplate(template.id!),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: color.withOpacity(0.4), width: 1),
                              ),
                              child: Text(
                                template.difficulty,
                                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),

                            Row(
                              children: [
                                const Icon(Icons.timer, size: 18, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text("${template.durationMinutes} хв", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                                const SizedBox(width: 16),

                                Icon(_getIconForMuscleGroup(template.muscleGroup), size: 18, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(template.muscleGroup, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                              ],
                            ),

                            const Divider(height: 24),

                            Text(
                              template.description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.black87),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => _showClientSelector(template),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.secondaryPurple,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("ПРИЗНАЧИТИ"),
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