import 'package:flutter/foundation.dart';

class NotebookPlanScheduleRequestDto {
  final int? id;
  final int childId;
  final int organizationId;
  final DateTime startDate;
  final DateTime? endDate;
  final List<String> lessonTypeList;
  final Set<int> serviceTypeIds;
  final String message;

  NotebookPlanScheduleRequestDto({
    this.id,
    required this.childId,
    required this.organizationId,
    required this.startDate,
    this.endDate,
    List<String>? lessonTypeList,
    Set<int>? serviceTypeIds,
    required this.message,
  })  : lessonTypeList = lessonTypeList ?? const [],
        serviceTypeIds = serviceTypeIds ?? const {};

  factory NotebookPlanScheduleRequestDto.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value, String fieldName) {
      if (value is DateTime) return value;
      if (value == null) {
        throw FormatException('Missing required date for $fieldName');
      }
      return DateTime.parse(value.toString());
    }

    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString());
    }

    int parseRequiredInt(dynamic value, String fieldName) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      final parsed = int.tryParse(value?.toString() ?? '');
      if (parsed == null) {
        throw FormatException('Invalid int for $fieldName: $value');
      }
      return parsed;
    }

    int? parseNullableInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString());
    }

    final rawLessons = map['lessonTypeList'];
    final parsedLessons = rawLessons is Iterable
        ? rawLessons.map((e) => e.toString()).toList()
        : <String>[];

    final rawServices = map['serviceTypeIds'];
    final parsedServices = rawServices is Iterable
        ? rawServices
        .map((e) => parseNullableInt(e))
        .whereType<int>()
        .toSet()
        : <int>{};

    return NotebookPlanScheduleRequestDto(
      id: parseNullableInt(map['id']),
      childId: parseRequiredInt(map['childId'] ?? map['child'], 'childId'),
      organizationId: parseRequiredInt(
        map['organizationId'] ?? map['organization'],
        'organizationId',
      ),
      startDate: parseDate(map['startDate'], 'startDate'),
      endDate: parseNullableDate(map['endDate']),
      lessonTypeList: parsedLessons,
      serviceTypeIds: parsedServices,
      message: (map['message'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) 'id': id,
      'childId': childId,
      'organizationId': organizationId,
      'startDate': startDate.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      'lessonTypeList': lessonTypeList,
      'serviceTypeIds': serviceTypeIds.toList(),
      'message': message,
    };
  }

  NotebookPlanScheduleRequestDto copyWith({
    int? id,
    int? childId,
    int? organizationId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    List<String>? lessonTypeList,
    Set<int>? serviceTypeIds,
    String? message,
  }) {
    return NotebookPlanScheduleRequestDto(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      organizationId: organizationId ?? this.organizationId,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      lessonTypeList: lessonTypeList ?? List<String>.from(this.lessonTypeList),
      serviceTypeIds: serviceTypeIds ?? Set<int>.from(this.serviceTypeIds),
      message: message ?? this.message,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotebookPlanScheduleRequestDto &&
        other.id == id &&
        other.childId == childId &&
        other.organizationId == organizationId &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        listEquals(other.lessonTypeList, lessonTypeList) &&
        setEquals(other.serviceTypeIds, serviceTypeIds) &&
        other.message == message;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      childId,
      organizationId,
      startDate,
      endDate,
      Object.hashAll(lessonTypeList),
      Object.hashAll(serviceTypeIds),
      message,
    );
  }

  @override
  String toString() {
    return 'NotebookPlanScheduleRequestDto(id: $id, childId: $childId, '
        'organizationId: $organizationId, startDate: $startDate, endDate: $endDate, '
        'lessonTypeList: $lessonTypeList, serviceTypeIds: $serviceTypeIds, '
        'message: $message)';
  }
}