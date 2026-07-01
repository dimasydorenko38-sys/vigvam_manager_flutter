import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';

import 'organization/organization_names_response_dto.dart';

class SelectableGenericItem<T> {
  final T id;
  final String title;

  SelectableGenericItem({required this.id, required this.title});

  factory SelectableGenericItem.fromListString(String str) {
    return SelectableGenericItem<T>( // <-- Обов'язково додаємо <T> сюди
      id: str as T,
      title: FieldMetadata.lessonTypeTranslations[str] ??  str
    );
  }

  factory SelectableGenericItem.fromOrganizationResponseDto(OrganizationNamesResponseDto dto) {
    return SelectableGenericItem<T>(
      id: dto.id as T,
      title: "${dto.organizationName} (${dto.address})",
    );
  }

  factory SelectableGenericItem.fromEmployeeEntity(EmployeeEntity dto) {
    return SelectableGenericItem<T>(
      id: dto.id as T,
      title: "${dto.lastName} ${dto.name}",
    );
  }

  factory SelectableGenericItem.fromRoleUser(RoleUser roleUser) {
    return SelectableGenericItem<T>(
      id: roleUser as T,
      title: FieldMetadata.roleUserTranslations[roleUser.name] ??  roleUser.name
    );
  }

  factory SelectableGenericItem.fromSourceClientResponseDto(SourceClientResponseDto dto) {
    return SelectableGenericItem<T>(
      id: dto.apiName as T,
      title: dto.displayName,
    );
  }

  factory SelectableGenericItem.fromRoleUserResponseDto(RoleUserResponseDto dto) {
    return SelectableGenericItem<T>(
      id: dto.apiName as T,
      title: dto.displayName,
    );
  }

  factory SelectableGenericItem.fromServiceTypeResponseDto(ServiceTypeResponseDto dto) {
    return SelectableGenericItem<T>(
      id: dto.id as T,
      title: dto.displayName,
    );
  }
}