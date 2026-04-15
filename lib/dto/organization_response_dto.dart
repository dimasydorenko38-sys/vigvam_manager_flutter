import 'package:json_annotation/json_annotation.dart';

part 'organization_response_dto.g.dart';

@JsonSerializable()
class OrganizationResponseDto{
  final int id;
  final String organizationName;
  final String organizationCity;
  final String? address;

  OrganizationResponseDto({
    required this.id,
    required this.organizationName,
    required this.organizationCity,
    this.address,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is OrganizationResponseDto && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  factory OrganizationResponseDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizationResponseDtoFromJson(json);
}
