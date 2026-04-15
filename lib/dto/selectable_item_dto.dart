import 'package:vigvam_manager/dto/source_client_response_dto.dart';

import 'organization_response_dto.dart';

class SelectableGenericItem<T> {
  final T id;
  final String title;

  SelectableGenericItem({required this.id, required this.title});

  factory SelectableGenericItem.fromOrganizationResponseDto(OrganizationResponseDto dto) {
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
}