import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:intl/intl.dart';

const _kAppBarTitleStyle = TextStyle(
  fontWeight: FontWeight.w900,
  color: Colors.white,
  fontSize: 28,
  letterSpacing: 1.5,
);

class CalendarScreen extends StatefulWidget {
  final User? trainer;

  const CalendarScreen({super.key, this.trainer});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<Map<String, dynamic>>> _events = {};
  List<Map<String, dynamic>> _selectedEvents = [];

  List<Map<String, dynamic>> _allEventsList = [];

  bool _isCalendarView = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    if (widget.trainer == null) return;

    final rawEvents = await DatabaseHelper.instance.getTrainerSchedule(widget.trainer!.id!);

    _allEventsList = List.from(rawEvents);

    final Map<DateTime, List<Map<String, dynamic>>> events = {};

    for (var event in rawEvents) {
      final dateStr = event['date'] as String;
      final date = DateTime.parse(dateStr);
      final dateKey = DateTime(date.year, date.month, date.day);

      if (events[dateKey] == null) {
        events[dateKey] = [];
      }
      events[dateKey]!.add(event);
    }

    if (mounted) {
      setState(() {
        _events = events;
        if (_selectedDay != null) {
          _selectedEvents = _getEventsForDay(_selectedDay!);
        }
      });
    }
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    final dateKey = DateTime(day.year, day.month, day.day);
    return _events[dateKey] ?? [];
  }

  void _toggleWorkoutStatus(int id, int currentStatus) async {
    final newStatus = currentStatus == 1 ? false : true;
    await DatabaseHelper.instance.updateWorkoutStatus(id, newStatus);
    await _loadEvents();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus ? 'Тренування позначено як виконане! 🎉' : 'Статус тренування скасовано',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: newStatus ? AppColors.secondaryPurple : Colors.grey,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  List<dynamic> _groupAllEventsByMonth() {
    if (_allEventsList.isEmpty) return [];

    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final DateFormat formatter = DateFormat.yMMMM('uk');

    for (var event in _allEventsList) {
      final date = DateTime.parse(event['date']);
      final key = formatter.format(date);

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(event);
    }

    final List<dynamic> finalList = [];
    for (var key in grouped.keys) {
      finalList.add(key);
      finalList.addAll(grouped[key]!);
    }
    return finalList;
  }

  String _formatTime(String? timeStr) {
    if (timeStr == null) return "";
    final parts = timeStr.split(':');
    if (parts.length < 2) return timeStr;
    final hour = int.parse(parts[0]).toString().padLeft(2, '0');
    final minute = int.parse(parts[1]).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.trainer == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('КАЛЕНДАР', style: _kAppBarTitleStyle),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: Icon(
                  _isCalendarView ? Icons.list : Icons.calendar_month,
                  color: Colors.white,
                  size: 28
              ),
              onPressed: () {
                setState(() {
                  _isCalendarView = !_isCalendarView;
                });
              },
              tooltip: _isCalendarView ? "Показати списком" : "Показати календар",
            ),
          ),
        ],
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
      body: _isCalendarView ? _buildCalendarView() : _buildListView(),
    );
  }

  Widget _buildCalendarView() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: TableCalendar(
            locale: 'uk_UA',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,

            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
              leftChevronIcon: Icon(Icons.chevron_left, color: AppColors.secondaryPurple),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppColors.secondaryPurple),
            ),

            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.secondaryPurple,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: AppColors.primaryGreen,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.orangeAccent,
                shape: BoxShape.circle,
              ),
              weekendTextStyle: TextStyle(color: Colors.redAccent),
            ),

            eventLoader: _getEventsForDay,

            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
                _selectedEvents = _getEventsForDay(selectedDay);
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    "Тренування на ${DateFormat('d MMMM', 'uk').format(_selectedDay!)}",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen.shade900
                    ),
                  ),
                ),

                Expanded(
                  child: _selectedEvents.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 50, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        Text(
                          "Немає запланованих тренувань",
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    itemCount: _selectedEvents.length,
                    itemBuilder: (context, index) => _buildWorkoutCard(_selectedEvents[index]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListView() {
    final groupedList = _groupAllEventsByMonth();

    if (groupedList.isEmpty) {
      return Center(
        child: Text(
            "У вас ще немає запланованих тренувань",
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          itemCount: groupedList.length,
          itemBuilder: (context, index) {
            final item = groupedList[index];

            if (item is String) {
              return Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3), width: 1),
                    ),
                    child: Text(
                      item.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.primaryGreen.shade800,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              );
            }

            return _buildWorkoutCard(item as Map<String, dynamic>, showDate: true);
          },
        ),
      ),
    );
  }

  Widget _buildWorkoutCard(Map<String, dynamic> event, {bool showDate = false}) {
    final isCompleted = event['isCompleted'] == 1;
    final date = DateTime.parse(event['date']);

    final timeRange = "${_formatTime(event['startTime'])} - ${_formatTime(event['endTime'])}";

    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: isCompleted
                  ? AppColors.primaryGreen.withOpacity(0.2)
                  : AppColors.secondaryPurple.withOpacity(0.1),
              child: Icon(
                  Icons.fitness_center,
                  color: isCompleted ? AppColors.primaryGreen : AppColors.secondaryPurple,
                  size: 20
              ),
            ),
          ],
        ),

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            if (showDate)
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  DateFormat('d MMMM', 'uk').format(date),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                ),
              ),

            if (timeRange.length > 3)
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: AppColors.secondaryPurple),
                    const SizedBox(width: 4),
                    Text(
                      timeRange,
                      style: const TextStyle(fontSize: 13, color: AppColors.secondaryPurple, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

            Text(
              "${event['firstName']} ${event['lastName']}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.primaryGreen.shade900,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: Colors.grey,
              ),
            ),
          ],
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            event['description'],
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
        ),

        trailing: IconButton(
          icon: Icon(
            isCompleted ? Icons.check_circle : Icons.check_circle_outline,
            color: isCompleted ? AppColors.secondaryPurple : Colors.grey,
            size: 28,
          ),
          onPressed: () => _toggleWorkoutStatus(event['id'], event['isCompleted']),
          tooltip: isCompleted ? "Позначити як невиконане" : "Позначити як виконане",
        ),
      ),
    );
  }
}