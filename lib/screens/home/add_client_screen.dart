import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/client_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddClientScreen extends StatefulWidget {
  final int trainerId;
  final Client? client;

  const AddClientScreen({super.key, required this.trainerId, this.client});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  File? _selectedImage;
  String _selectedGender = 'male';
  DateTime? _selectedBirthDate;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      _firstNameController.text = widget.client!.firstName;
      _lastNameController.text = widget.client!.lastName;
      _notesController.text = widget.client!.notes;
      _selectedGender = widget.client!.gender;
      _selectedBirthDate = widget.client!.birthDate;
      if (widget.client!.photoPath != null) {
        _selectedImage = File(widget.client!.photoPath!);
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _notesController.dispose();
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
          content: Text(
            'Не вдалося вибрати фото: $e',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.redAccent.shade200,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _pickBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime(2000),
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
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryGreen,
              ),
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

  void _saveClient() async {
    if (_formKey.currentState!.validate()) {
      final client = Client(
        id: widget.client?.id,
        trainerId: widget.trainerId,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        notes: _notesController.text.trim(),
        photoPath: _selectedImage?.path,
        gender: _selectedGender,
        birthDate: _selectedBirthDate,
      );

      try {
        if (widget.client == null) {
          await DatabaseHelper.instance.addClient(client);
        } else {
          await DatabaseHelper.instance.updateClient(client);
        }

        if (!mounted) return;
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.client == null ? 'Клієнта додано!' : 'Зміни збережено!',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.secondaryPurple,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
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

  TextStyle get _inputTextStyle => TextStyle(
      color: AppColors.primaryGreen.shade900,
      fontWeight: FontWeight.bold
  );

  TextStyle get _labelTextStyle => const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 16
  );

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.client != null;

    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
            isEditMode ? 'Редагування клієнта' : 'Новий клієнт',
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
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: _showImageSourceActionSheet,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        backgroundImage: _selectedImage != null ? FileImage(_selectedImage!) : null,
                        child: _selectedImage == null
                            ? const Icon(Icons.person_add, size: 50, color: AppColors.primaryGreen)
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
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
                maxLength: 30,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  counterStyle: const TextStyle(color: Colors.white),
                  prefixIcon: Icon(Icons.person_outline, color: AppColors.primaryGreen.shade900),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: Colors.white, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Введіть ім'я";

                  if (value.length < 2) return "Ім'я має бути не менше 2 символів";
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text("Прізвище", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lastNameController,
                style: _inputTextStyle,
                maxLength: 30,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  counterStyle: const TextStyle(color: Colors.white),
                  prefixIcon: Icon(Icons.person, color: AppColors.primaryGreen.shade900),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: Colors.white, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Введіть прізвище";

                  if (value.length < 2) return "Прізвище має бути не менше 2 символів";
                  return null;
                },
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
              const SizedBox(height: 24),

              Text("Примітки (необов'язково)", style: _labelTextStyle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                style: _inputTextStyle,
                maxLength: 200,
                maxLines: 4,
                minLines: 1,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.note_alt_outlined, color: AppColors.primaryGreen.shade900),
                  counterStyle: const TextStyle(color: Colors.white),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: const BorderSide(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _saveClient,
                child: Text(isEditMode ? 'ЗБЕРЕГТИ ЗМІНИ' : 'ЗБЕРЕГТИ КЛІЄНТА'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}