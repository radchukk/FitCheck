import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/workout_template_model.dart';
import 'package:fitcheck/services/database_helper.dart';

class AddEditTemplateScreen extends StatefulWidget {
  final WorkoutTemplate? template;

  const AddEditTemplateScreen({super.key, this.template});

  @override
  State<AddEditTemplateScreen> createState() => _AddEditTemplateScreenState();
}

class _AddEditTemplateScreenState extends State<AddEditTemplateScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedDifficulty = 'Початковий';
  String _selectedMuscleGroup = 'Все тіло';

  final List<String> _muscleGroups = [
    'Все тіло', 'Ноги', 'Спина', 'Кардіо', 'Груди', 'Руки', 'Прес'
  ];

  final List<String> _difficulties = ['Початковий', 'Середній', 'Високий'];

  @override
  void initState() {
    super.initState();
    if (widget.template != null) {
      _titleController.text = widget.template!.title;
      _descriptionController.text = widget.template!.description;
      _durationController.text = widget.template!.durationMinutes.toString();
      _selectedDifficulty = widget.template!.difficulty;

      if (_muscleGroups.contains(widget.template!.muscleGroup)) {
        _selectedMuscleGroup = widget.template!.muscleGroup;
      } else {
        _selectedMuscleGroup = 'Все тіло';
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _saveTemplate() async {
    if (_formKey.currentState!.validate()) {
      final template = WorkoutTemplate(
        id: widget.template?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        muscleGroup: _selectedMuscleGroup,
        difficulty: _selectedDifficulty,
        durationMinutes: int.parse(_durationController.text),
      );

      try {
        if (widget.template == null) {
          await DatabaseHelper.instance.addTemplate(template);

          if (!mounted) return;
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Новий шаблон створено!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: AppColors.secondaryPurple,
            ),
          );
        } else {
          await DatabaseHelper.instance.updateTemplate(template);

          if (!mounted) return;
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Шаблон оновлено!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: AppColors.secondaryPurple,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Помилка при збереженні',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.redAccent.shade200,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  TextStyle get _labelTextStyle => const TextStyle(
      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16
  );

  TextStyle get _inputTextStyle => TextStyle(
      color: AppColors.primaryGreen.shade900,
      fontWeight: FontWeight.bold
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.template == null ? 'Новий шаблон' : 'Редагування',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Text("Назва тренування", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: _inputTextStyle,
                maxLength: 50,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.title, color: AppColors.primaryGreen.shade900),
                ),
                validator: (val) => val!.isEmpty ? "Введіть назву" : null,
              ),
              const SizedBox(height: 24),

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
              const SizedBox(height: 24),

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
              const SizedBox(height: 24),

              Text("Тривалість (хв)", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,

                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.timer, color: AppColors.primaryGreen.shade900),
                ),

                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return "Введіть тривалість";
                  }
                  final n = int.tryParse(val);
                  if (n == null || n <= 0) {
                    return "Має бути більше 0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text("Список вправ", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 6,
                maxLength: 500,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.list_alt, color: AppColors.primaryGreen.shade900),
                  alignLabelWithHint: true,
                ),
                validator: (val) => val!.isEmpty ? "Введіть опис" : null,
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _saveTemplate,
                child: Text(widget.template == null ? 'СТВОРИТИ ШАБЛОН' : 'ЗБЕРЕГТИ ЗМІНИ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}