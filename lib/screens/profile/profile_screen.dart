import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/models/client_model.dart';
import 'package:fitcheck/screens/auth/login_screen.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/screens/profile/edit_profile_screen.dart';
import 'package:fitcheck/screens/home/client_details_screen.dart';
import 'dart:io';

// Єдиний стиль заголовка
const _kAppBarTitleStyle = TextStyle(
  fontWeight: FontWeight.w900,
  color: Colors.white,
  fontSize: 28,
  letterSpacing: 1.5,
);

class ProfileScreen extends StatefulWidget {
  final User trainer;

  const ProfileScreen({super.key, required this.trainer});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _clientCount = 0;
  int _totalWorkoutsCount = 0;
  late User _currentTrainer;
  List<Client> _recentClients = [];

  @override
  void initState() {
    super.initState();
    // Спочатку беремо дані з конструктора (щоб екран не був порожнім до завантаження)
    _currentTrainer = widget.trainer;
    // Одразу завантажуємо свіжі дані з бази
    _loadData();
  }

  // 🔥 ОНОВЛЕНИЙ МЕТОД: Завантажує і статистику, і актуальні дані профілю
  void _loadData() async {
    // 1. Завантажуємо статистику
    final clients = await DatabaseHelper.instance.getClients(widget.trainer.id!);
    final workoutsCount = await DatabaseHelper.instance.getTotalWorkoutsCount(widget.trainer.id!);
    final recent = await DatabaseHelper.instance.getRecentClients(widget.trainer.id!, 3);

    // 2. 🔥 Завантажуємо оновленого юзера (щоб побачити нове фото/ім'я)
    final updatedUser = await DatabaseHelper.instance.getUser(widget.trainer.id!);

    if (mounted) {
      setState(() {
        _clientCount = clients.length;
        _totalWorkoutsCount = workoutsCount;
        _recentClients = recent;

        // Якщо користувача знайдено в базі - оновлюємо його дані на екрані
        if (updatedUser != null) {
          _currentTrainer = updatedUser;
        }
      });
    }
  }

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  // Метод видалення акаунту
  void _deleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Видалити акаунт?', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'Увага! Це призведе до видалення вашого профілю та ВСІХ даних (клієнтів, тренувань, шаблонів). Цю дію неможливо скасувати.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Скасувати', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await DatabaseHelper.instance.deleteDatabaseFile();
                  if (context.mounted) {
                    // Перехід на екран входу з повідомленням
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(message: 'Акаунт успішно видалено.'),
                      ),
                          (route) => false,
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Помилка: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
              child: const Text('ВИДАЛИТИ', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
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
        title: const Text('ПРОФІЛЬ', style: _kAppBarTitleStyle),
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // --- Аватар ---
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage: _currentTrainer.photoPath != null
                    ? FileImage(File(_currentTrainer.photoPath!))
                    : null,
                child: _currentTrainer.photoPath == null
                    ? Text(
                  _currentTrainer.firstName.isNotEmpty ? _currentTrainer.firstName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 48, color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                )
                    : null,
              ),
            ),
            const SizedBox(height: 24),

            // --- Ім'я та Кнопка редагування ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    "${_currentTrainer.firstName} ${_currentTrainer.lastName}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white70, size: 20),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfileScreen(trainer: _currentTrainer),
                      ),
                    );

                    // Якщо повернулися після успішного збереження
                    if (result == true) {
                      _loadData(); // 🔥 Перезавантажуємо всі дані
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Дані оновлено!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          backgroundColor: AppColors.secondaryPurple,
                        ),
                      );
                    }
                  },
                  tooltip: "Редагувати профіль",
                ),
              ],
            ),

            // Спеціалізація
            if (_currentTrainer.specialization != null && _currentTrainer.specialization!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  _currentTrainer.specialization!,
                  style: const TextStyle(fontSize: 18, color: Colors.white, fontStyle: FontStyle.italic),
                ),
              ),

            const SizedBox(height: 4),
            Text(
              _currentTrainer.email,
              style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500),
            ),

            const SizedBox(height: 32),

            // --- Статистика (Картка) ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  // Перший ряд
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem("Клієнтів", _clientCount.toString(), Icons.people),
                      Container(height: 40, width: 1, color: Colors.grey.withOpacity(0.3)),
                      _buildStatItem("Тренувань", _totalWorkoutsCount.toString(), Icons.fitness_center),
                    ],
                  ),

                  // Другий ряд (Вага/Зріст)
                  if (_currentTrainer.weight != null || _currentTrainer.height != null) ...[
                    const SizedBox(height: 16),
                    Divider(color: Colors.grey.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (_currentTrainer.weight != null)
                          _buildStatItem("Вага", "${_currentTrainer.weight} кг", Icons.monitor_weight),
                        if (_currentTrainer.weight != null && _currentTrainer.height != null)
                          Container(height: 40, width: 1, color: Colors.grey.withOpacity(0.3)),
                        if (_currentTrainer.height != null)
                          _buildStatItem("Зріст", "${_currentTrainer.height} см", Icons.height),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),

            // --- Останні додані клієнти ---
            if (_recentClients.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Останні додані клієнти",
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Column(
                  children: _recentClients.map((client) {
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        backgroundImage: client.photoPath != null ? FileImage(File(client.photoPath!)) : null,
                        child: client.photoPath == null
                            ? Text(client.firstName[0].toUpperCase(), style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold))
                            : null,
                      ),
                      title: Text('${client.firstName} ${client.lastName}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ClientDetailsScreen(client: client),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),
            ],

            // --- Кнопка Виходу ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, color: AppColors.secondaryPurple),
                label: const Text("ВИЙТИ З АКАУНТУ"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.secondaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // --- Кнопка Видалення Акаунту ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _deleteAccount(context),
                icon: const Icon(Icons.delete_forever, color: Colors.white),
                label: const Text("ВИДАЛИТИ АКАУНТ"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.shade200,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text(
              "FitCheck v1.0.0",
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.secondaryPurple, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}