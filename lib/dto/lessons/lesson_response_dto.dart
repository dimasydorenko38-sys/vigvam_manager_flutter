import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';

class LessonResponseDto {
  int id; //view
  int? parentPlanId;
  String lessonStatus; // Dropdown
  String lessonType;//Dropdown
  String lessonCategory; // view
  DateTime lessonDateTime;  //input Date / time role
  DateTime? lessonEndTime; //input Date / time role
  String comments; //input

  int serviceTypeId; //Dropdown
  int organizationId; //Dropdown
  int employeeId; //Dropdown
  int? childId; //Dropdown


  //<editor-fold desc="Data Methods">
  LessonResponseDto({
    required this.id,
    required this.lessonStatus,
    required this.lessonType,
    required this.lessonCategory,
    required this.lessonDateTime,
    required this.lessonEndTime,
    required this.comments,
    required this.serviceTypeId,
    required this.organizationId,
    required this.employeeId,
    this.childId,
    this.parentPlanId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is LessonResponseDto &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              lessonStatus == other.lessonStatus &&
              lessonType == other.lessonType &&
              lessonCategory == other.lessonCategory &&
              lessonDateTime == other.lessonDateTime &&
              lessonEndTime == other.lessonEndTime &&
              comments == other.comments &&
              serviceTypeId == other.serviceTypeId &&
              organizationId == other.organizationId &&
              employeeId == other.employeeId &&
              childId == other.childId);

  @override
  int get hashCode =>
      id.hashCode ^
      lessonStatus.hashCode ^
      lessonType.hashCode ^
      lessonCategory.hashCode ^
      lessonDateTime.hashCode ^
      lessonEndTime.hashCode ^
      comments.hashCode ^
      serviceTypeId.hashCode ^
      organizationId.hashCode ^
      employeeId.hashCode ^
      childId.hashCode;

  @override
  String toString() {
    return 'LessonResponseDto{' +
        ' id: $id,' +
        ' lessonStatus: $lessonStatus,' +
        ' lessonType: $lessonType,' +
        ' lessonCategory: $lessonCategory,' +
        ' lessonDateTime: $lessonDateTime,' +
        ' lessonEndTime: $lessonEndTime,' +
        ' comments: $comments,' +
        ' serviceTypeId: $serviceTypeId,' +
        ' organizationId: $organizationId,' +
        ' employeeId: $employeeId,' +
        ' childId: $childId,' +
        '}';
  }

  LessonResponseDto copyWith({
    int? id,
    String? lessonStatus,
    String? lessonType,
    String? category,
    DateTime? lessonDateTime,
    DateTime? lessonEndTime,
    DateTime? updatedLessonStatus,
    String? comments,
    int? serviceTypeId,
    int? organizationId,
    int? employeeId,
    int? childId,
  }) {
    return LessonResponseDto(
      id: id ?? this.id,
      lessonStatus: lessonStatus ?? this.lessonStatus,
      lessonType: lessonType ?? this.lessonType,
      lessonCategory: category ?? this.lessonCategory,
      lessonDateTime: lessonDateTime ?? this.lessonDateTime,
      lessonEndTime: lessonEndTime ?? this.lessonEndTime,
      comments: comments ?? this.comments,
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      organizationId: organizationId ?? this.organizationId,
      employeeId: employeeId ?? this.employeeId,
      childId: childId ?? this.childId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'lessonStatus': this.lessonStatus,
      'lessonType': this.lessonType,
      'lessonCategory': this.lessonCategory,
      'lessonDateTime': this.lessonDateTime.toIso8601String(),
      'lessonEndTime': this.lessonEndTime?.toIso8601String(),
      'comments': this.comments,
      'serviceTypeId': this.serviceTypeId,
      'organizationId': this.organizationId,
      'employeeId': this.employeeId,
      'childId': this.childId,
      'parentPlanId': this.parentPlanId,
    };
  }

  factory LessonResponseDto.fromMap(Map<String, dynamic> map) {
    return LessonResponseDto(
      id: map['id'] as int,
      parentPlanId: map['parentPlanId'] as int?,
      lessonStatus: map['lessonStatus'] as String,
      lessonType: map['lessonType'] as String,
      lessonCategory: map['lessonCategory'] as String,

      // ✅ Парсимо рядки у DateTime
      lessonDateTime: DateTime.parse(map['lessonDateTime']),
      lessonEndTime: map['lessonEndTime'] != null
          ? DateTime.parse(map['lessonEndTime'])
          : null,
      comments: (map['comments'] as String?) ?? "",
      serviceTypeId: map['serviceTypeId'] as int,
      organizationId: map['organizationId'] as int,
      employeeId: map['employeeId'] as int,

      // ✅ Додаємо знак ? бо в класі int? childId;
      childId: map['childId'] as int?,
    );
  }
//</editor-fold>
}