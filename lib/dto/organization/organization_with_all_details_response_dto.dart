
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';

class OrganizationWithAllDetailsResponseDto {
  int id;
  String organizationName;
  String organizationCity;
  String? address;
  Map<String, SettingLessonsTimeResponseDto> settingLessonsTimesList;
  List<PriceOrganizationResponseDto>? priceList;
  Status status;

  //<editor-fold desc="Data Methods">
  OrganizationWithAllDetailsResponseDto({
    required this.id,
    required this.organizationName,
    required this.organizationCity,
    this.address,
    required this.settingLessonsTimesList,
    this.priceList,
    required this.status,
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
          settingLessonsTimesList == other.settingLessonsTimesList &&
          priceList == other.priceList &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      organizationName.hashCode ^
      organizationCity.hashCode ^
      address.hashCode ^
      settingLessonsTimesList.hashCode ^
      priceList.hashCode ^
      status.hashCode;

  @override
  String toString() {
    return 'OrganizationWithAllDetailsResponseDto{' +
        ' id: $id,' +
        ' organizationName: $organizationName,' +
        ' organizationCity: $organizationCity,' +
        ' address: $address,' +
        ' settingLessons: $settingLessonsTimesList,' +
        ' price: $priceList,' +
        ' status: $status,' +
        '}';
  }

  OrganizationWithAllDetailsResponseDto copyWith({
    int? id,
    String? organizationName,
    String? organizationCity,
    String? address,
    Map<String, SettingLessonsTimeResponseDto>? settingLessons,
    List<PriceOrganizationResponseDto>? price,
    Status? status,
  }) {
    return OrganizationWithAllDetailsResponseDto(
      id: id ?? this.id,
      organizationName: organizationName ?? this.organizationName,
      organizationCity: organizationCity ?? this.organizationCity,
      address: address ?? this.address,
      settingLessonsTimesList: settingLessons ?? this.settingLessonsTimesList,
      priceList: price ?? this.priceList,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'organizationId': id,
      'organizationName': organizationName,
      'organizationCity': organizationCity,
      'address': address,
      'status': status.name,
      'settingLessonsTimesList': settingLessonsTimesList.values.map((v) => v.toMap()).toList(),
      'priceList': priceList?.map((e) => e.toMap()).toList() ?? [],
    };
  }


  factory OrganizationWithAllDetailsResponseDto.fromMap(Map<String, dynamic> map) {
    return OrganizationWithAllDetailsResponseDto(
      id: map['id'] as int,
      organizationName: map['organizationName'] as String,
      organizationCity: map['organizationCity'] as String,
      address: map['address'] as String?, // Дозволяємо null

      // Обробка Map: конвертуємо Map<String, dynamic> у Map<String, SettingLessonsTimeResponseDto>
      settingLessonsTimesList: (map['settingLessons'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(
          key,
          SettingLessonsTimeResponseDto.fromMap(value as Map<String, dynamic>),
        ),
      ),

      // Обробка List: конвертуємо List<dynamic> у List<PriceOrganizationResponseDto>
      priceList: (map['price'] as List<dynamic>?)
          ?.map((e) => PriceOrganizationResponseDto.fromMap(e as Map<String, dynamic>))
          .toList(),

      status: map['status'] != null
          ? Status.values.byName(map['status'] as String)
          : Status.DISABLED,
    );
  }

  //</editor-fold>
}



