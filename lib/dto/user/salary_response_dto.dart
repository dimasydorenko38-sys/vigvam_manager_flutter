import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class SalaryResponseDto {
  int id;
  int serviceType;
  String lessonType;
  int value;
  int? premiumValue;
  int? weekendValue;
  int contractEmployee;
  DateTime? activatedDate;
  int? createdById;
  DateTime? createdAt;
  int? lastModifiedBy;
  DateTime? lastModifiedDate;
  DateTime? disableDate;
  Status status;


  CardDataModel toCardDataModelWithDropDown(AccessProvider accessProvider ,DataProvider dataProvider) {

    final service = dataProvider.activeServiceTypes.firstWhereOrNull((list) => list.id == serviceType);

    List<SelectableGenericItem> services = dataProvider.activeServiceTypes.map((s) => SelectableGenericItem.fromServiceTypeResponseDto(s)).toList();
    List<SelectableGenericItem> lessonTypeList = accessProvider.lessonTypes.map((l) => SelectableGenericItem.lessonStatusFromListString(l)).toList();

    return CardDataModel(
      id: id,
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(key: "serviceType" ,value: service?.id, isDropdown: true, dropdownItems:  services ),
        CardField(key: "lessonType", value: lessonType, isDropdown: true, dropdownItems: lessonTypeList),
        CardField(key: "value", value: value),
        CardField(key: "premiumValue", value: premiumValue),
        CardField(key: "weekendValue", value: weekendValue)
      ],
    );
  }

  CardDataModel toCardUpdateDataModel(BuildContext context) {

    DataProvider dataProvider = context.read<DataProvider>();
    AccessProvider accessProvider = context.read<AccessProvider>();

    final service = dataProvider.activeServiceTypes.firstWhereOrNull((list) => list.id == serviceType);

    List<SelectableGenericItem> services = dataProvider.activeServiceTypes.map((s) => SelectableGenericItem.fromServiceTypeResponseDto(s)).toList();
    List<SelectableGenericItem> lessonTypeList = accessProvider.lessonTypes.map((l) => SelectableGenericItem.lessonStatusFromListString(l)).toList();

    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "activatedDate", value: FieldMetadata.formatDate(activatedDate), isDatePicker: true,),
        CardField(key: "value", value: value),
        CardField(key: "premiumValue", value: premiumValue),
        CardField(key: "weekendValue", value: weekendValue)
      ],
    );
  }



  CardDataModel toCardDataModelForInfo(DataProvider dataProvider) {

    final service = dataProvider.activeServiceTypes.firstWhereOrNull((list) => list.id == serviceType);


    return CardDataModel(
      id: id,
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(key: "serviceType" ,value: service?.displayName ?? "–"),
        CardField(key: "lessonType", value: FieldMetadata.lessonTypeTranslations[lessonType]),
        CardField(key: "value", value: value.toString()),
        CardField(key: "premiumValue", value: premiumValue.toString()),
        CardField(key: 'weekendValue', value: weekendValue.toString()),
        CardField(key: "contractEmployee", value: contractEmployee.toString()),
        CardField(key: "activatedDate", value: FieldMetadata.formatDate(activatedDate)),
        CardField(key: "createdById", value: createdById.toString()),
        CardField(key: "createdAt", value: FieldMetadata.formatDate(createdAt)),
      ],
    );
  }

  //<editor-fold desc="Data Methods">
  SalaryResponseDto({
    required this.id,
    required this.serviceType,
    required this.lessonType,
    required this.value,
    required this.premiumValue,
    required this.weekendValue,
    required this.contractEmployee,
    required this.activatedDate,
    required this.createdById,
    required this.createdAt,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.disableDate,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalaryResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          serviceType == other.serviceType &&
          lessonType == other.lessonType &&
          value == other.value &&
          premiumValue == other.premiumValue &&
          contractEmployee == other.contractEmployee &&
          activatedDate == other.activatedDate &&
          createdById == other.createdById &&
          createdAt == other.createdAt &&
          lastModifiedBy == other.lastModifiedBy &&
          lastModifiedDate == other.lastModifiedDate &&
          disableDate == other.disableDate &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      serviceType.hashCode ^
      lessonType.hashCode ^
      value.hashCode ^
      premiumValue.hashCode ^
      contractEmployee.hashCode ^
      activatedDate.hashCode ^
      createdById.hashCode ^
      createdAt.hashCode ^
      lastModifiedBy.hashCode ^
      lastModifiedDate.hashCode ^
      disableDate.hashCode ^
      status.hashCode;

  @override
  String toString() {
    return 'SalaryResponseDto{' +
        ' id: $id,' +
        ' serviceType: $serviceType,' +
        ' lessonType: $lessonType,' +
        ' value: $value,' +
        ' premiumValue: $premiumValue,' +
        ' contractEmployee: $contractEmployee,' +
        ' activatedDate: $activatedDate,' +
        ' createdById: $createdById,' +
        ' createdAt: $createdAt,' +
        ' lastModifiedBy: $lastModifiedBy,' +
        ' lastModifiedDate: $lastModifiedDate,' +
        ' disableDate: $disableDate,' +
        ' status: $status,' +
        '}';
  }

  SalaryResponseDto copyWith({
    int? id,
    int? serviceType,
    String? lessonType,
    int? value,
    int? premiumValue,
    int? contractEmployee,
    DateTime? activatedDate,
    int? createdById,
    DateTime? createdAt,
    int? lastModifiedBy,
    DateTime? lastModifiedDate,
    DateTime? disableDate,
    Status? status,
  }) {
    return SalaryResponseDto(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      lessonType: lessonType ?? this.lessonType,
      value: value ?? this.value,
      premiumValue: premiumValue ?? this.premiumValue,
      weekendValue: weekendValue ?? this.weekendValue,
      contractEmployee: contractEmployee ?? this.contractEmployee,
      activatedDate: activatedDate ?? this.activatedDate,
      createdById: createdById ?? this.createdById,
      createdAt: createdAt ?? this.createdAt,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      lastModifiedDate: lastModifiedDate ?? this.lastModifiedDate,
      disableDate: disableDate ?? this.disableDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'serviceType': this.serviceType,
      'lessonType': this.lessonType,
      'value': this.value,
      'premiumValue': this.premiumValue,
      'weekendValue': this.weekendValue,
      'contractEmployee': this.contractEmployee,
      'activatedDate': this.activatedDate,
      'createdById': this.createdById,
      'createdAt': this.createdAt,
      'lastModifiedBy': this.lastModifiedBy,
      'lastModifiedDate': this.lastModifiedDate,
      'disableDate': this.disableDate,
      'status': this.status,
    };
  }

  factory SalaryResponseDto.fromMap(Map<String, dynamic> map) {
    return SalaryResponseDto(
      id: map['id'] as int,
      serviceType: map['serviceType'] as int,
      lessonType: map['lessonType'] as String,
      value: map['value'] as int,
      // Змінюємо на nullable, якщо приходить null
      premiumValue: map['premiumValue'] as int?,
      weekendValue: map['weekendValue'] as int?,
      contractEmployee: map['contractEmployee'] as int,
      // DateTime потрібно перевіряти на null
      activatedDate: map['activatedDate'] != null ? DateTime.tryParse(map['activatedDate']) : null,
      createdById: map['createdById'] as int?,
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      lastModifiedBy: map['lastModifiedBy'] as int?,
      lastModifiedDate: map['lastModifiedDate'] != null ? DateTime.tryParse(map['lastModifiedDate']) : null,
      disableDate: map['disableDate'] != null ? DateTime.tryParse(map['disableDate']) : null,
      status: Status.values.byName(map['status'] as String), // Важливо: enum краще брати через byName
    );
  }

  //</editor-fold>
}
