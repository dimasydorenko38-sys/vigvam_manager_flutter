import 'package:flutter/material.dart';

class SettingLessonsTimeResponseDto {
  String lessonType;
  TimeOfDay firstHourOfWork;
  TimeOfDay lastHourOfWork;
  int lessonDurationMinutes;
  int breakDurationMinutes;

  //<editor-fold desc="Data Methods">
  SettingLessonsTimeResponseDto({
    required this.lessonType,
    required this.firstHourOfWork,
    required this.lastHourOfWork,
    required this.lessonDurationMinutes,
    required this.breakDurationMinutes,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingLessonsTimeResponseDto &&
          runtimeType == other.runtimeType &&
          lessonType == other.lessonType &&
          firstHourOfWork == other.firstHourOfWork &&
          lastHourOfWork == other.lastHourOfWork &&
          lessonDurationMinutes == other.lessonDurationMinutes &&
          breakDurationMinutes == other.breakDurationMinutes);

  @override
  int get hashCode =>
      lessonType.hashCode ^
      firstHourOfWork.hashCode ^
      lastHourOfWork.hashCode ^
      lessonDurationMinutes.hashCode ^
      breakDurationMinutes.hashCode;

  @override
  String toString() {
    return 'SettingLessonsTimeResponseDto{' +
        ' lessonType: $lessonType,' +
        ' firstHourOfWork: $firstHourOfWork,' +
        ' lastHourOfWork: $lastHourOfWork,' +
        ' lessonDurationMinutes: $lessonDurationMinutes,' +
        ' breakDurationMinutes: $breakDurationMinutes,' +
        '}';
  }

  SettingLessonsTimeResponseDto copyWith({
    String? lessonType,
    TimeOfDay? firstHourOfWork,
    TimeOfDay? lastHourOfWork,
    int? lessonDurationMinutes,
    int? breakDurationMinutes,
  }) {
    return SettingLessonsTimeResponseDto(
      lessonType: lessonType ?? this.lessonType,
      firstHourOfWork: firstHourOfWork ?? this.firstHourOfWork,
      lastHourOfWork: lastHourOfWork ?? this.lastHourOfWork,
      lessonDurationMinutes: lessonDurationMinutes ?? this.lessonDurationMinutes,
      breakDurationMinutes: breakDurationMinutes ?? this.breakDurationMinutes,
    );
  }

  Map<String, dynamic> toMap() {
    // Функція для перетворення TimeOfDay у String "HH:mm:ss"
    String formatTimeOfDay(TimeOfDay time) {
      final String hour = time.hour.toString().padLeft(2, '0');
      final String minute = time.minute.toString().padLeft(2, '0');
      return "$hour:$minute:00"; // Додаємо секунди для сумісності з LocalTime
    }

    return {
      'lessonType': lessonType is Enum ? lessonType : lessonType.toString(),
      'firstHourOfWork': formatTimeOfDay(firstHourOfWork), // ПЕРЕТВОРЮЄМО В РЯДОК ТУТ
      'lastHourOfWork': formatTimeOfDay(lastHourOfWork),   // І ТУТ
      'lessonDurationMinutes': lessonDurationMinutes,
      'breakDurationMinutes': breakDurationMinutes,
    };
  }

  factory SettingLessonsTimeResponseDto.fromMap(Map<String, dynamic> map) {
    TimeOfDay parseTime(String time) {
      final parts = time.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    return SettingLessonsTimeResponseDto(
      lessonType: map['lessonType'] as String,
      firstHourOfWork: parseTime(map['firstHourOfWork'] as String),
      lastHourOfWork: parseTime(map['lastHourOfWork'] as String),
      lessonDurationMinutes: map['lessonDurationMinutes'] as int,
      breakDurationMinutes: map['breakDurationMinutes'] as int,
    );
  }

  //</editor-fold>
}