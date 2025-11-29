import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  final User trainer;

  const EditProfileScreen({super.key, required this.trainer});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _specializationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime? _selectedBirthDate;
  File? _selectedImage;
  String _selectedGender = 'male';

  @override
  void initState() {
    super.initState();
    _firstNameController.text = widget.trainer.firstName;
    _lastNameController.text = widget.trainer.lastName;
    _emailController.text = widget.trainer.email;

    if (widget.trainer.photoPath != null) {
      _selectedImage = File(widget.trainer.photoPath!);
    }
    if (widget.trainer.weight != null) {
      _weightController.text = widget.trainer.weight.toString();
    }
    if (widget.trainer.height != null) {
      _heightController.text = widget.trainer.height.toString();
    }
    if (widget.trainer.specialization != null) {
      _specializationController.text = widget.trainer.specialization!;
    }
    if (widget.trainer.gender != null) {
      _selectedGender = widget.trainer.gender!;
    }
    _selectedBirthDate = widget.trainer.birthDate;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не вдалося вибрати фото: $e', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.secondaryPurple),
                title: const Text('Вибрати з галереї', style: TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.secondaryPurple),
                title: const Text('Зробити фото', style: TextStyle(color: Colors.black87)),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime(1990),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: AppColors.primaryGreen),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      final updatedTrainer = User(
        id: widget.trainer.id,
        email: _emailController.text.trim(),
        password: widget.trainer.password,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        photoPath: _selectedImage?.path,
        weight: double.tryParse(_weightController.text),
        height: double.tryParse(_heightController.text),
        birthDate: _selectedBirthDate,
        specialization: _specializationController.text.trim(),
        gender: _selectedGender,
      );

      try {
        await DatabaseHelper.instance.updateUser(updatedTrainer);

        if (!mounted) return;

        Navigator.pop(context, true);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Профіль оновлено!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: AppColors.secondaryPurple,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Помилка при збереженні', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  TextStyle get _inputTextStyle => TextStyle(color: AppColors.primaryGreen.shade900, fontWeight: FontWeight.bold);
  TextStyle get _labelTextStyle => const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16);

  InputDecoration get _inputDecoration => InputDecoration(
    fillColor: Colors.white,
    filled: true,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: Colors.white, width: 1.5),
    ),

    errorStyle: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Редагування профілю', style: TextStyle(fontWeight: FontWeight.bold)),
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
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: _showImageSourceActionSheet,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        backgroundImage: _selectedImage != null
                            ? FileImage(_selectedImage!)
                            : null,
                        child: _selectedImage == null
                            ? Text(
                          widget.trainer.firstName.isNotEmpty ? widget.trainer.firstName[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 40, color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                        )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _showImageSourceActionSheet,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: AppColors.secondaryPurple, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              Text("Ім'я", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _firstNameController,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(prefixIcon: Icon(Icons.person_outline, color: AppColors.primaryGreen.shade900)),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Введіть ім'я";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text("Прізвище", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lastNameController,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(prefixIcon: Icon(Icons.person, color: AppColors.primaryGreen.shade900)),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Введіть прізвище";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text("Email", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(prefixIcon: Icon(Icons.email_outlined, color: AppColors.primaryGreen.shade900)),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Введіть email";
                  }
                  if (!value.contains('@')) {
                    return "Некоректний email";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text("Спеціалізація", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _specializationController,
                style: _inputTextStyle,
                decoration: _inputDecoration.copyWith(
                  prefixIcon: Icon(Icons.work_outline, color: AppColors.primaryGreen.shade900),
                  hintText: "Напр. Йога, Бокс...",
                  hintStyle: TextStyle(color: AppColors.primaryGreen.shade900.withOpacity(0.5)),
                ),

              ),
              const SizedBox(height: 24),

              Text("Стать", style: _labelTextStyle),
              const SizedBox(height: 8),
              Theme(
                data: Theme.of(context).copyWith(
                  unselectedWidgetColor: Colors.white,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Чоловік', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        value: 'male',
                        groupValue: _selectedGender,
                        activeColor: AppColors.secondaryPurple,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (value) => setState(() => _selectedGender = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Жінка', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        value: 'female',
                        groupValue: _selectedGender,
                        activeColor: AppColors.secondaryPurple,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (value) => setState(() => _selectedGender = value!),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Вага (кг)", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          style: _inputTextStyle,
                          decoration: _inputDecoration.copyWith(
                            prefixIcon: Icon(Icons.monitor_weight_outlined, color: AppColors.primaryGreen.shade900),
                          ),
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              final n = double.tryParse(value);
                              if (n == null || n <= 0) {
                                return "Некоректно";
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Зріст (см)", style: _labelTextStyle),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _heightController,
                          keyboardType: TextInputType.number,
                          style: _inputTextStyle,
                          decoration: _inputDecoration.copyWith(
                            prefixIcon: Icon(Icons.height, color: AppColors.primaryGreen.shade900),
                          ),
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              final n = double.tryParse(value);
                              if (n == null || n <= 0) {
                                return "Некоректно";
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text("Дата народження", style: _labelTextStyle),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickBirthDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedBirthDate == null
                            ? "Оберіть дату"
                            : DateFormat('dd.MM.yyyy').format(_selectedBirthDate!),
                        style: _inputTextStyle.copyWith(fontSize: 16),
                      ),
                      Icon(Icons.cake, color: AppColors.primaryGreen.shade900),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _saveChanges,
                child: const Text('ЗБЕРЕГТИ ЗМІНИ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}