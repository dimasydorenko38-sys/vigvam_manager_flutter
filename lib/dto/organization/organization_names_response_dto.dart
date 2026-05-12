
import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/dynamic_update_card.dart';

class OrganizationNamesResponseDto {
  final int id;
  final String organizationName;
  final String organizationCity;
  final String? address;

  //<editor-fold desc="Data Methods">
  const OrganizationNamesResponseDto({
    required this.id,
    required this.organizationName,
    required this.organizationCity,
    this.address,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is OrganizationNamesResponseDto &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              organizationName == other.organizationName &&
              organizationCity == other.organizationCity &&
              address == other.address
          );


  @override
  int get hashCode =>
      id.hashCode ^
      organizationName.hashCode ^
      organizationCity.hashCode ^
      address.hashCode;


  @override
  String toString() {
    return 'OrganizationResponseDto{' +
        ' id: $id,' +
        ' organizationName: $organizationName,' +
        ' organizationCity: $organizationCity,' +
        ' address: $address,' +
        '}';
  }


  OrganizationNamesResponseDto copyWith({
    int? id,
    String? organizationName,
    String? organizationCity,
    String? address,
  }) {
    return OrganizationNamesResponseDto(
      id: id ?? this.id,
      organizationName: organizationName ?? this.organizationName,
      organizationCity: organizationCity ?? this.organizationCity,
      address: address ?? this.address,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'organizationName': this.organizationName,
      'organizationCity': this.organizationCity,
      'address': this.address,
    };
  }

  factory OrganizationNamesResponseDto.fromMap(Map<String, dynamic> map) {
    return OrganizationNamesResponseDto(
      id: map['id'] as int,
      organizationName: map['organizationName'] as String,
      organizationCity: map['organizationCity'] as String? ?? '',
      address: map['address'] as String? ?? '',
    );
  }


//</editor-fold>

  CardDataModel toCardData() {
    return CardDataModel(
      id: id,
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
          keyboardType: TextInputType.streetAddress, // Спеціальний тип для адрес
        ),
      ],
    );
  }

}