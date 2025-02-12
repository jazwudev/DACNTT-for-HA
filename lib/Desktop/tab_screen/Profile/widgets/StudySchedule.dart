// lib/Desktop/tab_screen/Profile/study_schedule.dart

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class StudySchedule extends StatelessWidget {
  const StudySchedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Color(0xFF1c49ff),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2010, 10, 16),
        lastDay: DateTime.utc(2030, 3, 14),
        focusedDay: DateTime.now(),
        calendarFormat: CalendarFormat.month,
        headerStyle: HeaderStyle(
          titleTextStyle: const TextStyle(fontSize: 14, color: Colors.white),
          leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.white),
          rightChevronIcon:
              const Icon(Icons.chevron_right, color: Colors.white),
          formatButtonVisible: false,
          decoration: BoxDecoration(
            color: Color(0xFF1c49ff).withAlpha((0.6 * 255).toInt()), 
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(fontSize: 12, color: Colors.white),
          weekendStyle: TextStyle(fontSize: 12, color: Colors.white70),
        ),
        calendarStyle: CalendarStyle(
          defaultTextStyle: const TextStyle(fontSize: 12, color: Colors.white),
          weekendTextStyle:
              const TextStyle(fontSize: 12, color: Colors.white70),
          outsideTextStyle:
              const TextStyle(fontSize: 12, color: Colors.white38),
          todayTextStyle: const TextStyle(fontSize: 12, color: Colors.white),
          // Định dạng ngày hôm nay và ngày được chọn
          todayDecoration: const BoxDecoration(
            color: Colors.blueAccent,
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: Colors.blue.shade900,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
