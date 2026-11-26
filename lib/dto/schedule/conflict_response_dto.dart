
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';

class ConflictResponseDto {
  TimeOfDay startTime;
  int employeeId;
  int planId;
  int factId;
  String lessonType;
  String message;

  //<editor-fold desc="Data Methods">
  ConflictResponseDto({
    required this.startTime,
    required this.employeeId,
    required this.planId,
    required this.factId,
    required this.lessonType,
    required this.message,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConflictResponseDto &&
          runtimeType == other.runtimeType &&
          startTime == other.startTime &&
          employeeId == other.employeeId &&
          planId == other.planId &&
          factId == other.factId &&
          lessonType == other.lessonType &&
          message == other.message);

  @override
  int get hashCode =>
      startTime.hashCode ^ employeeId.hashCode ^ planId.hashCode ^ factId.hashCode ^ lessonType.hashCode ^ message.hashCode;

  @override
  String toString() {
    return 'ConflictResponseDto{' +
        ' startTime: $startTime,' +
        ' employeeId: $employeeId,' +
        ' planId: $planId,' +
        ' factId: $factId,' +
        ' lessonType: $lessonType,' +
        ' message: $message,' +
        '}';
  }

  ConflictResponseDto copyWith({
    TimeOfDay? startTime,
    int? employeeId,
    int? planId,
    int? factId,
    String? lessonType,
    String? message,
  }) {
    return ConflictResponseDto(
      startTime: startTime ?? this.startTime,
      employeeId: employeeId ?? this.employeeId,
      planId: planId ?? this.planId,
      factId: factId ?? this.factId,
      lessonType: lessonType ?? this.lessonType,
      message: message ?? this.message,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startTime': this.startTime,
      'employeeId': this.employeeId,
      'planId': this.planId,
      'factId': this.factId,
      'lessonType': this.lessonType,
      'message': this.message,
    };
  }

  factory ConflictResponseDto.fromMap(Map<String, dynamic> map) {
    return ConflictResponseDto(
      startTime: FieldMetadata.parseTimeOfDay(map['startTime']) as TimeOfDay,
      employeeId: map['employeeId'] as int,
      planId: map['planId'] as int,
      factId: map['factId'] as int,
      lessonType: map['lessonType'] as String,
      message: map['message'] as String,
    );
  }

  //</editor-fold>
}
