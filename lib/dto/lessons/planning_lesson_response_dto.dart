import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';

class PlanningLessonResponseDto {
  int id;
  TimeOfDay? lessonTime;
  TimeOfDay? lessonEndTime;
  DayOfWeek lessonDayOfWeek;
  String lessonStatus;
  DateTime? updatedLessonStatus;
  int serviceTypeId;
  String lessonType;
  String category;
  int organizationId;
  int employeeId;
  int? childId;
  String comments;

  //<editor-fold desc="Data Methods">
  PlanningLessonResponseDto({
    required this.id,
    required this.lessonTime,
    required this.lessonEndTime,
    required this.lessonDayOfWeek,
    required this.lessonStatus,
    required this.updatedLessonStatus,
    required this.serviceTypeId,
    required this.lessonType,
    required this.category,
    required this.organizationId,
    required this.employeeId,
    required this.childId,
    required this.comments,
  });



  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanningLessonResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          lessonTime == other.lessonTime &&
          lessonEndTime == other.lessonEndTime &&
          lessonDayOfWeek == other.lessonDayOfWeek &&
          lessonStatus == other.lessonStatus &&
          updatedLessonStatus == other.updatedLessonStatus &&
          serviceTypeId == other.serviceTypeId &&
          lessonType == other.lessonType &&
          category == other.category &&
          organizationId == other.organizationId &&
          employeeId == other.employeeId &&
          childId == other.childId &&
          comments == other.comments);

  @override
  int get hashCode =>
      id.hashCode ^
      lessonTime.hashCode ^
      lessonEndTime.hashCode ^
      lessonDayOfWeek.hashCode ^
      lessonStatus.hashCode ^
      updatedLessonStatus.hashCode ^
      serviceTypeId.hashCode ^
      lessonType.hashCode ^
      category.hashCode ^
      organizationId.hashCode ^
      employeeId.hashCode ^
      childId.hashCode ^
      comments.hashCode;

  @override
  String toString() {
    return 'PlanningLessonResponseDto{' +
        ' id: $id,' +
        ' lessonTime: $lessonTime,' +
        ' lessonEndTime: $lessonEndTime,' +
        ' lessonDayOfWeek: $lessonDayOfWeek,' +
        ' lessonStatus: $lessonStatus,' +
        ' updatedLessonStatus: $updatedLessonStatus,' +
        ' serviceTypeId: $serviceTypeId,' +
        ' lessonType: $lessonType,' +
        ' category: $category,' +
        ' organizationId: $organizationId,' +
        ' employeeId: $employeeId,' +
        ' childId: $childId,' +
        ' comments: $comments,' +
        '}';
  }

  PlanningLessonResponseDto copyWith({
    int? id,
    TimeOfDay? lessonTime,
    TimeOfDay? lessonEndTime,
    DayOfWeek? lessonDayOfWeek,
    String? lessonStatus,
    DateTime? updatedLessonStatus,
    int? serviceTypeId,
    String? lessonType,
    String? category,
    int? organizationId,
    int? employeeId,
    int? childId,
    String? comments,
  }) {
    return PlanningLessonResponseDto(
      id: id ?? this.id,
      lessonTime: lessonTime ?? this.lessonTime,
      lessonEndTime: lessonEndTime ?? this.lessonEndTime,
      lessonDayOfWeek: lessonDayOfWeek ?? this.lessonDayOfWeek,
      lessonStatus: lessonStatus ?? this.lessonStatus,
      updatedLessonStatus: updatedLessonStatus ?? this.updatedLessonStatus,
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      lessonType: lessonType ?? this.lessonType,
      category: category ?? this.category,
      organizationId: organizationId ?? this.organizationId,
      employeeId: employeeId ?? this.employeeId,
      childId: childId ?? this.childId,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,

      // Переводимо TimeOfDay у рядок "HH:mm:ss"
      'lessonTime': this.lessonTime != null
          ? '${this.lessonTime!.hour.toString().padLeft(2, '0')}:${this.lessonTime!.minute.toString().padLeft(2, '0')}:00'
          : null,

      'lessonEndTime': this.lessonEndTime != null
          ? '${this.lessonEndTime!.hour.toString().padLeft(2, '0')}:${this.lessonEndTime!.minute.toString().padLeft(2, '0')}:00'
          : null,

      // Переводимо Enum DayOfWeek у його назву (наприклад, "MONDAY") через .name
      'lessonDayOfWeek': this.lessonDayOfWeek?.name,

      'lessonStatus': this.lessonStatus,
      'updatedLessonStatus': this.updatedLessonStatus?.toIso8601String(),
      'serviceTypeId': this.serviceTypeId,
      'lessonType': this.lessonType,
      'category': this.category,
      'organizationId': this.organizationId,
      'employeeId': this.employeeId,
      'childId': this.childId,
      'comments': this.comments,
    };
  }

  factory PlanningLessonResponseDto.fromMap(Map<String, dynamic> map) {
    return PlanningLessonResponseDto(
      id: map['id'] as int,
      lessonTime: FieldMetadata.parseTimeOfDay(map['lessonTime']),
      lessonEndTime:  FieldMetadata.parseTimeOfDay(map['lessonEndTime']),
      lessonDayOfWeek: map['lessonDayOfWeek'] != null ? DayOfWeek.fromString(map['lessonDayOfWeek'].toString()) : DayOfWeek.SATURDAY,
      lessonStatus: map['lessonStatus'] as String,
      updatedLessonStatus: map['updatedLessonStatus'] != null ? DateTime.tryParse(map['updatedLessonStatus'].toString()) : null,      serviceTypeId: map['serviceTypeId'] as int,
      lessonType: map['lessonType'] as String,
      category: map['category'] as String,
      organizationId: map['organizationId'] as int,
      employeeId: map['employeeId'] as int,
      childId: map['childId'] as int?,
      comments: map['comments'] as String,
    );
  }

  //</editor-fold>
}