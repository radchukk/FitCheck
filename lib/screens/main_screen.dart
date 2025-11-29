import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/screens/home/home_screen.dart';
import 'package:fitcheck/screens/templates/templates_screen.dart';
import 'package:fitcheck/screens/calendar/calendar_screen.dart';
import 'package:fitcheck/screens/profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final User trainer;

  const MainScreen({super.key, required this.trainer});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      HomeScreen(trainer: widget.trainer),
      TemplatesScreen(trainer: widget.trainer),
      CalendarScreen(trainer: widget.trainer),
      ProfileScreen(trainer: widget.trainer),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: _screens[_selectedIndex],

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.secondaryPurple,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Клієнти',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.fitness_center),
              label: 'Тренування',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month),
              label: 'Календар',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Профіль',
            ),
          ],
        ),
      ),
    );
  }
}