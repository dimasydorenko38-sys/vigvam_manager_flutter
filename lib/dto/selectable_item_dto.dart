import 'dart:ui';

import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';

import 'organization/organization_names_response_dto.dart';

class SelectableGenericItem<T> {
  final T? id;
  final String title;
  final Color? color;

  SelectableGenericItem({required this.id, required this.title, this.color});

  factory SelectableGenericItem.lessonTypeFromListString(String str) {
    return SelectableGenericItem<T>(
      // <-- Обов'язково додаємо <T> сюди
      id: str as T,
      title: FieldMetadata.lessonTypeTranslations[str] ?? str,
    );
  }

  factory SelectableGenericItem.lessonStatusFromListString(String str) {
    LessonStatusData lessonStatusData = FieldMetadata.getLessonStatusConfig(str);
    return SelectableGenericItem<T>(
      id: str as T,
      title: lessonStatusData.translation,
      color: lessonStatusData.color
    );
  }

  factory SelectableGenericItem.fromOrganizationResponseDto(OrganizationNamesResponseDto dto) {
    return SelectableGenericItem<T>(id: dto.id as T, title: "${dto.organizationName} (${dto.address})");
  }

  factory SelectableGenericItem.fromEmployeeEntity(EmployeeEntity dto) {
    return SelectableGenericItem<T>(id: dto.id as T, title: "${dto.lastName} ${dto.name}");
  }

  factory SelectableGenericItem.fromChildEntity(ChildEntity dto) {
    return SelectableGenericItem<T>(id: dto.id as T, title: "${dto.lastName} ${dto.name} ${dto.secondName}");
  }

  factory SelectableGenericItem.fromEmployeeNameDto(EmployeeNameResponseDto dto) {
    return SelectableGenericItem<T>(id: dto.id as T, title: "${dto.lastName} ${dto.name}");
  }

  factory SelectableGenericItem.fromRoleUser(RoleUser roleUser) {
    return SelectableGenericItem<T>(id: roleUser as T, title: FieldMetadata.roleUserTranslations[roleUser.name] ?? roleUser.name);
  }

  factory SelectableGenericItem.fromSourceClientResponseDto(SourceClientResponseDto dto) {
    return SelectableGenericItem<T>(id: dto.apiName as T, title: dto.displayName);
  }

  factory SelectableGenericItem.fromRoleUserResponseDto(RoleUserResponseDto dto) {
    return SelectableGenericItem<T>(id: dto.apiName as T, title: dto.displayName);
  }

  factory SelectableGenericItem.fromServiceTypeResponseDto(ServiceTypeResponseDto dto) {
    return SelectableGenericItem<T>(id: dto.id as T, title: dto.displayName);
  }

  factory SelectableGenericItem.fromDayOfWeek(DayOfWeek day) {
    return SelectableGenericItem<T>(id: day as T, title: day.fullName);
  }}
