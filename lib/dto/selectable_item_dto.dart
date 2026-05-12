import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';

import 'organization/organization_names_response_dto.dart';

class SelectableGenericItem<T> {
  final T id;
  final String title;

  SelectableGenericItem({required this.id, required this.title});

  factory SelectableGenericItem.fromOrganizationResponseDto(OrganizationNamesResponseDto dto) {
    return SelectableGenericItem(
      id: dto.id as T,
      title: "${dto.organizationName} (${dto.address})",
    );
  }

  factory SelectableGenericItem.fromSourceClientResponseDto(SourceClientResponseDto dto) {
    return SelectableGenericItem(
      id: dto.apiName as T,
      title: dto.displayName,
    );
  }

  factory SelectableGenericItem.fromRoleUserResponseDto(RoleUserResponseDto dto) {
    return SelectableGenericItem(
      id: dto.apiName as T,
      title: dto.displayName,
    );
  }
}