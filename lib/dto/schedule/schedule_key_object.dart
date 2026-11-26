import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';

class ScheduleKeyObject {
  final DayOfWeek? dayOfWeek;
  final DateTime? date;
  final TimeOfDay timeOfDay;
  final int employeeId;

  // Використовуємо іменовані параметри з required
  const ScheduleKeyObject({
    required this.dayOfWeek,
    required this.date,
    required this.timeOfDay,
    required this.employeeId,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ScheduleKeyObject) return false;
    final dayMatch = other.dayOfWeek == dayOfWeek;
    final dateMatch = other.date == date;
    final timeMatch = other.timeOfDay.hour == timeOfDay.hour && other.timeOfDay.minute == timeOfDay.minute;
    final employeeMatch = other.employeeId == employeeId;
    return dayMatch && dateMatch && timeMatch && employeeMatch;
  }

  @override
  int get hashCode => Object.hash(dayOfWeek, date, timeOfDay, employeeId);
}