
import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';

class OrganizationNamesResponseDto {
  final int id;
  final String organizationName;
  final String organizationCity;
  final String? address;
  final Status? status;


  CardDataModel toCardData() {
    return CardDataModel(
      id: id,
      isEnabled: status == null ? null : (status == Status.ENABLED),
      fields: [
        CardField(
          key: 'organizationName',
          value: organizationName,
          keyboardType: TextInputType.text,
        ),
        CardField(
          key: 'organizationCity',
          value: organizationCity,
          keyboardType: TextInputType.text,
        ),
        CardField(
          key: 'address',
          value: address ?? '',
          keyboardType: TextInputType.streetAddress,
        ),
      ],
    );
  }

//<editor-fold desc="Data Methods">


  const OrganizationNamesResponseDto({
    required this.id,
    required this.organizationName,
    required this.organizationCity,
    this.address,
    this.status,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is OrganizationNamesResponseDto &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              organizationName == other.organizationName &&
              organizationCity == other.organizationCity &&
              address == other.address &&
              status == other.status
          );


  @override
  int get hashCode =>
      id.hashCode ^
      organizationName.hashCode ^
      organizationCity.hashCode ^
      address.hashCode ^
      status.hashCode;


  @override
  String toString() {
    return 'OrganizationNamesResponseDto{' +
        ' id: $id,' +
        ' organizationName: $organizationName,' +
        ' organizationCity: $organizationCity,' +
        ' address: $address,' +
        ' status: $status,' +
        '}';
  }


  OrganizationNamesResponseDto copyWith({
    int? id,
    String? organizationName,
    String? organizationCity,
    String? address,
    Status? status,
  }) {
    return OrganizationNamesResponseDto(
      id: id ?? this.id,
      organizationName: organizationName ?? this.organizationName,
      organizationCity: organizationCity ?? this.organizationCity,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'organizationName': this.organizationName,
      'organizationCity': this.organizationCity,
      'address': this.address,
      'status': this.status,
    };
  }

  factory OrganizationNamesResponseDto.fromMap(Map<String, dynamic> map) {
    return OrganizationNamesResponseDto(
      id: map['id'] as int,
      organizationName: map['organizationName'] as String,
      organizationCity: map['organizationCity'] as String,
      address: map['address'] as String?,
      status: map['status'] != null
          ? Status.values.byName(map['status'] as String)
          : null,    );
  }


//</editor-fold>
}