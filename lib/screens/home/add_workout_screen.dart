import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/workout_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:intl/intl.dart';

class AddWorkoutScreen extends StatefulWidget {
  final int clientId;
  final String? initialDescription;
  final Workout? workoutToEdit;

  const AddWorkoutScreen({
    super.key,
    required this.clientId,
    this.initialDescription,
    this.workoutToEdit,
  });

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _durationController = TextEditingController(text: '60');
  final _formKey = GlobalKey<FormState>();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();

  int? _templateDuration;

  String _selectedDifficulty = 'Початковий';
  String _selectedMuscleGroup = 'Все тіло';

  final List<String> _muscleGroups = [
    'Все тіло', 'Ноги', 'Спина', 'Кардіо', 'Груди', 'Руки', 'Прес'
  ];

  final List<String> _difficulties = ['Початковий', 'Середній', 'Високий'];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _endTime = _addMinutesToTime(_startTime, 60);

    if (widget.workoutToEdit != null) {
      final w = widget.workoutToEdit!;
      _selectedDate = w.date;
      _startTime = w.startTime;
      _endTime = w.endTime;
      _descriptionController.text = w.description;
      _notesController.text = w.notes ?? '';

      if (_difficulties.contains(w.difficulty)) {
        _selectedDifficulty = w.difficulty;
      }
      if (_muscleGroups.contains(w.muscleGroup)) {
        _selectedMuscleGroup = w.muscleGroup;
      }
    }
    else if (widget.initialDescription != null) {
      _descriptionController.text = widget.initialDescription!;
    }

    _updateDurationFromTimes();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _notesController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  TimeOfDay _addMinutesToTime(TimeOfDay time, int minutes) {
    final totalMinutes = time.hour * 60 + time.minute + minutes;
    final newHour = (totalMinutes ~/ 60) % 24;
    final newMinute = totalMinutes % 60;
    return TimeOfDay(hour: newHour, minute: newMinute);
  }

  int _calculateDurationMinutes(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    int diff = endMinutes - startMinutes;
    if (diff < 0) diff += 24 * 60;
    return diff;
  }

  void _updateDurationFromTimes() {
    final duration = _calculateDurationMinutes(_startTime, _endTime);
    _durationController.text = duration.toString();
  }

  void _onDurationChanged(String value) {
    final duration = int.tryParse(value);
    if (duration != null && duration > 0) {
      setState(() {
        _endTime = _addMinutesToTime(_startTime, duration);
      });
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryGreen,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime(bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
      builder: (context, child) {

        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primaryGreen,
                onPrimary: Colors.white,
                onSurface: Colors.black,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
          if (_templateDuration != null) {
            _endTime = _addMinutesToTime(_startTime, _templateDuration!);
          } else {
            final currentDuration = int.tryParse(_durationController.text) ?? 60;
            if (currentDuration > 0) {
              _endTime = _addMinutesToTime(_startTime, currentDuration);
            } else {
              _endTime = _addMinutesToTime(_startTime, 60);
            }
          }
        } else {
          _endTime = picked;
          _templateDuration = null;
        }
        _updateDurationFromTimes();
      });
    }
  }

  void _showTemplateSelector() async {
    final templates = await DatabaseHelper.instance.getTemplates();

    if (!mounted) return;

    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Бібліотека шаблонів порожня', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              child: Text("Оберіть шаблон", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: templates.length,
                itemBuilder: (context, index) {
                  final template = templates[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.secondaryPurple.withOpacity(0.2),
                      child: const Icon(Icons.fitness_center, color: AppColors.secondaryPurple, size: 20),
                    ),
                    title: Text(template.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${template.durationMinutes} хв • ${template.difficulty}"),
                    onTap: () {
                      setState(() {
                        _descriptionController.text = "${template.title}\n\n${template.description}";
                        _templateDuration = template.durationMinutes;
                        _endTime = _addMinutesToTime(_startTime, template.durationMinutes);
                        _updateDurationFromTimes();

                        if (_difficulties.contains(template.difficulty)) {
                          _selectedDifficulty = template.difficulty;
                        }
                        if (_muscleGroups.contains(template.muscleGroup)) {
                          _selectedMuscleGroup = template.muscleGroup;
                        }
                      });
                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Шаблон завантажено! Час: ${template.durationMinutes} хв.',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: AppColors.secondaryPurple,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  bool _isTimeOverlap(TimeOfDay newStart, TimeOfDay newEnd, TimeOfDay existingStart, TimeOfDay existingEnd) {
    final int newStartMin = newStart.hour * 60 + newStart.minute;
    final int newEndMin = newEnd.hour * 60 + newEnd.minute;
    final int existingStartMin = existingStart.hour * 60 + existingStart.minute;
    final int existingEndMin = existingEnd.hour * 60 + existingEnd.minute;

    final int adjustedNewEndMin = (newEndMin < newStartMin) ? newEndMin + 24 * 60 : newEndMin;
    final int adjustedExistingEndMin = (existingEndMin < existingStartMin) ? existingEndMin + 24 * 60 : existingEndMin;

    return newStartMin < adjustedExistingEndMin && adjustedNewEndMin > existingStartMin;
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return false;
    }
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _saveWorkout() async {
    if (_isSaving) return;

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        final duration = int.tryParse(_durationController.text);
        if (duration == null || duration <= 0) {
          throw Exception("Некоректна тривалість");
        }

        final existingWorkouts = await DatabaseHelper.instance.getClientWorkouts(widget.clientId);

        final workoutsOnSelectedDate = existingWorkouts.where((w) {
          if (widget.workoutToEdit != null && w.id == widget.workoutToEdit!.id) {
            return false;
          }
          return isSameDay(w.date, _selectedDate);
        }).toList();

        bool hasOverlap = false;
        for (var w in workoutsOnSelectedDate) {
          if (_isTimeOverlap(_startTime, _endTime, w.startTime, w.endTime)) {
            hasOverlap = true;
            break;
          }
        }

        if (hasOverlap) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Неможливо зберегти: Час перетинається з іншим тренуванням!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.redAccent.shade200,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          setState(() => _isSaving = false);
          return;
        }

        final newWorkout = Workout(
          id: widget.workoutToEdit?.id,
          clientId: widget.clientId,
          date: _selectedDate,
          startTime: _startTime,
          endTime: _endTime,
          description: _descriptionController.text.trim(),
          notes: _notesController.text.trim(),
          difficulty: _selectedDifficulty,
          muscleGroup: _selectedMuscleGroup,
        );

        if (widget.workoutToEdit == null) {
          await DatabaseHelper.instance.addWorkout(newWorkout);
        } else {
          await DatabaseHelper.instance.updateWorkout(newWorkout);
        }

        if (!mounted) return;
        Navigator.pop(context, true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.workoutToEdit == null ? 'Тренування збережено!' : 'Зміни збережено!',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.secondaryPurple,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } catch (e) {
        setState(() => _isSaving = false);
        String errorMsg = 'Помилка при збереженні';
        if (e.toString().contains('no such column')) {
          errorMsg = 'Помилка бази даних. Спробуйте перевстановити додаток.';
        } else if (e.toString().contains('Некоректна тривалість')) {
          errorMsg = 'Введіть коректну тривалість тренування';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.redAccent.shade200,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  TextStyle get _inputTextStyle => TextStyle(
    color: AppColors.primaryGreen.shade900,
    fontWeight: FontWeight.bold,
  );

  TextStyle get _labelTextStyle => const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  TextStyle get _dropdownTextStyle => TextStyle(
      color: AppColors.primaryGreen.shade900,
      fontWeight: FontWeight.bold
  );

  BoxDecoration get _containerDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.white, width: 1.5),
  );

  InputDecoration get _inputDecoration => InputDecoration(
    fillColor: Colors.white,
    filled: true,
    counterStyle: const TextStyle(color: Colors.white),
    hintStyle: TextStyle(color: AppColors.primaryGreen.shade900.withOpacity(0.5)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: Colors.white, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
            widget.workoutToEdit == null ? 'Нове тренування' : 'Редагування',
            style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.fitness_center, size: 60, color: Colors.white),
              const SizedBox(height: 24),

              Text("Дата тренування", style: _labelTextStyle),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: _containerDecoration,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd.MM.yyyy').format(_selectedDate),
                        style: _inputTextStyle.copyWith(fontSize: 16),
                      ),
                      Icon(Icons.calendar_today, color: AppColors.primaryGreen.shade900),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Початок", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickTime(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                            decoration: _containerDecoration,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _startTime.format(context),
                                  style: _inputTextStyle.copyWith(fontSize: 16),
                                ),
                                Icon(Icons.access_time, color: AppColors.primaryGreen.shade900, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Кінець", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickTime(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                            decoration: _containerDecoration,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _endTime.format(context),
                                  style: _inputTextStyle.copyWith(fontSize: 16),
                                ),
                                Icon(Icons.access_time_filled, color: AppColors.primaryGreen.shade900, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text("Тривалість (хв)", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.timer, color: AppColors.primaryGreen.shade900),
                ),
                onChanged: _onDurationChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Введіть тривалість";
                  final n = int.tryParse(value);
                  if (n == null || n <= 0) return "Має бути більше 0";
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Група м'язів", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: _containerDecoration,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedMuscleGroup,
                              isExpanded: true,
                              dropdownColor: Colors.white,
                              icon: Icon(Icons.arrow_drop_down, color: AppColors.primaryGreen.shade900),
                              items: _muscleGroups.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value, style: _dropdownTextStyle),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedMuscleGroup = val!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Складність", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: _containerDecoration,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedDifficulty,
                              isExpanded: true,
                              dropdownColor: Colors.white,
                              icon: Icon(Icons.arrow_drop_down, color: AppColors.primaryGreen.shade900),
                              items: _difficulties.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value, style: _dropdownTextStyle),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedDifficulty = val!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Опис тренування", style: _labelTextStyle),
                  if (widget.workoutToEdit == null)
                    TextButton.icon(
                      onPressed: _showTemplateSelector,
                      icon: const Icon(Icons.library_books, color: Colors.white, size: 18),
                      label: const Text(
                        "З шаблону",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                      ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                style: _inputTextStyle,
                maxLength: 500,
                minLines: 3,
                maxLines: 10,
                decoration: _inputDecoration.copyWith(
                  hintText: "Наприклад: Жим лежачи 3х10...",
                  prefixIcon: Icon(Icons.list_alt, color: AppColors.primaryGreen.shade900),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Введіть опис тренування" : null,
              ),
              const SizedBox(height: 24),

              Text("Коментар тренера (необов'язково)", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                style: _inputTextStyle,
                maxLength: 200,
                minLines: 1,
                maxLines: 3,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.note, color: AppColors.primaryGreen.shade900),
                ),
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _saveWorkout,
                child: _isSaving
                    ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(color: AppColors.secondaryPurple, strokeWidth: 2)
                )
                    : Text(widget.workoutToEdit == null ? 'ЗБЕРЕГТИ ТРЕНУВАННЯ' : 'ЗБЕРЕГТИ ЗМІНИ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}