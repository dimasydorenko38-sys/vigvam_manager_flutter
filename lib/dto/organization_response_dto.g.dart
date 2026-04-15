// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrganizationResponseDto _$OrganizationResponseDtoFromJson(
  Map<String, dynamic> json,
) => OrganizationResponseDto(
  id: (json['id'] as num).toInt(),
  organizationName: json['organizationName'] as String,
  organizationCity: json['organizationCity'] as String,
  address: json['address'] as String?,
);

Map<String, dynamic> _$OrganizationResponseDtoToJson(
  OrganizationResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'organizationName': instance.organizationName,
  'organizationCity': instance.organizationCity,
  'address': instance.address,
};
