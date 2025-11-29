import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/models/user_model.dart';
import 'dart:math' as math;

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  void _register() async {
    if (_formKey.currentState!.validate()) {
      final user = User(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      try {
        await DatabaseHelper.instance.registerUser(user);
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Акаунт створено успішно! Увійдіть, використовуючи свої дані.',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: AppColors.secondaryPurple,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Помилка реєстрації: ${e.toString().replaceAll("Exception: ", "")}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.redAccent.shade200,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Стиль тексту вводу: темно-зелений
  TextStyle get _inputTextStyle => TextStyle(
    color: AppColors.primaryGreen.shade900,
    fontWeight: FontWeight.bold,
  );

  // Стиль заголовків: білий
  TextStyle get _labelTextStyle => const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  // Уніфікований стиль полів вводу
  InputDecoration get _inputDecoration => InputDecoration(
    fillColor: Colors.white,
    filled: true,
    counterStyle: const TextStyle(color: Colors.white),
    hintStyle: TextStyle(color: AppColors.primaryGreen.shade900.withOpacity(0.5)),

    // 🔥 АКТИВНА РАМКА (Фіолетова)
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: AppColors.secondaryPurple, width: 2.0),
    ),

    // НЕАКТИВНА РАМКА (Біла)
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: Colors.white, width: 1.5),
    ),

    // РАМКА ПОМИЛКИ (Червона)
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),
      borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                Transform.rotate(
                  angle: math.pi,
                  child: const Icon(
                    Icons.fitness_center,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Створення акаунту',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),

                // --- Ім'я ---
                Text("Ім'я", style: _labelTextStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _firstNameController,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.primaryGreen.shade900),
                  ),
                  validator: (value) => value != null && value.isEmpty ? "Введіть ім'я" : null,
                ),
                const SizedBox(height: 24),

                // --- Прізвище ---
                Text("Прізвище", style: _labelTextStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lastNameController,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    prefixIcon: Icon(Icons.person, color: AppColors.primaryGreen.shade900),
                  ),
                  validator: (value) => value != null && value.isEmpty ? "Введіть прізвище" : null,
                ),
                const SizedBox(height: 24),

                // --- Email ---
                Text("Email", style: _labelTextStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    prefixIcon: Icon(Icons.email_outlined, color: AppColors.primaryGreen.shade900),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Введіть email';
                    if (!value.contains('@')) return 'Введіть коректний email';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // --- Пароль ---
                Text("Пароль", style: _labelTextStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryGreen.shade900),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.primaryGreen.shade900,
                      ),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                  validator: (value) =>
                  value != null && value.length < 6 ? "Пароль має бути > 6 символів" : null,
                ),
                const SizedBox(height: 24),

                // --- Повтор пароля ---
                Text("Повторіть пароль", style: _labelTextStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  style: _inputTextStyle,
                  decoration: _inputDecoration.copyWith(
                    prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryGreen.shade900),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.primaryGreen.shade900,
                      ),
                      onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Повторіть пароль";
                    if (value != _passwordController.text) return "Паролі не співпадають";
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _register,
                  child: const Text('ЗАРЕЄСТРУВАТИСЬ'),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Вже маєте акаунт? ',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondaryPurple,
                      ),
                      child: const Text(
                        'Увійти',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.secondaryPurple,
                          color: AppColors.secondaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}