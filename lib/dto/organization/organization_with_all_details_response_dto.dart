
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';

class OrganizationWithAllDetailsResponseDto {
  int id;
  String organizationName;
  String organizationCity;
  String address;
  Map<String, SettingLessonsTimeResponseDto> settingLessons;
  List<PriceOrganizationResponseDto> price;

  //<editor-fold desc="Data Methods">
  OrganizationWithAllDetailsResponseDto({
    required this.id,
    required this.organizationName,
    required this.organizationCity,
    required this.address,
    required this.settingLessons,
    required this.price,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrganizationWithAllDetailsResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          organizationName == other.organizationName &&
          organizationCity == other.organizationCity &&
          address == other.address &&
          settingLessons == other.settingLessons &&
          price == other.price);

  @override
  int get hashCode =>
      id.hashCode ^
      organizationName.hashCode ^
      organizationCity.hashCode ^
      address.hashCode ^
      settingLessons.hashCode ^
      price.hashCode;

  @override
  String toString() {
    return 'OrganizationWithAllDetailsResponseDto{' +
        ' id: $id,' +
        ' organizationName: $organizationName,' +
        ' organizationCity: $organizationCity,' +
        ' address: $address,' +
        ' settingLessons: $settingLessons,' +
        ' price: $price,' +
        '}';
  }

  OrganizationWithAllDetailsResponseDto copyWith({
    int? id,
    String? organizationName,
    String? organizationCity,
    String? address,
    Map<String, SettingLessonsTimeResponseDto>? settingLessons,
    List<PriceOrganizationResponseDto>? price,
  }) {
    return OrganizationWithAllDetailsResponseDto(
      id: id ?? this.id,
      organizationName: organizationName ?? this.organizationName,
      organizationCity: organizationCity ?? this.organizationCity,
      address: address ?? this.address,
      settingLessons: settingLessons ?? this.settingLessons,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'organizationName': this.organizationName,
      'organizationCity': this.organizationCity,
      'address': this.address,
      'settingLessons': this.settingLessons,
      'price': this.price,
    };
  }

  factory OrganizationWithAllDetailsResponseDto.fromMap(Map<String, dynamic> map) {
    return OrganizationWithAllDetailsResponseDto(
      id: map['id'] as int,
      organizationName: map['organizationName'] as String,
      organizationCity: map['organizationCity'] as String,
      address: map['address'] as String,

      settingLessons: (map['settingLessons'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(
            key,
            SettingLessonsTimeResponseDto.fromMap(value as Map<String, dynamic>)
        ),
      ),

      price: (map['price'] as List<dynamic>)
          .map((item) => PriceOrganizationResponseDto.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  //</editor-fold>
}



