import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class PriceOrganizationResponseDto {
  int id;
  DateTime activatedDate;
  int serviceTypeId;
  String lessonType;
  int? valueOnePay;
  int? valueSubscriptionPay;
  int organizationId;

  CardDataModel toCardData() {
    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "activatedDate", value: activatedDate, keyboardType: TextInputType.datetime),
        CardField(key: "serviceTypeId", value: serviceTypeId),
        CardField(key: "lessonType", value: FieldMetadata.lessonTypeTranslations[lessonType]),
        CardField(key: "valueOnePay", value: valueOnePay),
        CardField(key: "valueSubscriptionPay", value: valueSubscriptionPay),
        CardField(key: "organizationId", value: organizationId),
      ],
    );
  }

  CardDataModel toCardDataWithProvider(AccessProvider accessProvider, DataProvider dataProvider) {
    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "activatedDate", value: DateFormat('yyyy-MM-dd (HH:mm)').format(activatedDate), keyboardType: TextInputType.datetime),
        CardField(
          key: "serviceTypeId",
          value: dataProvider.allServiceTypes.any((serviceType) => serviceTypeId == serviceType.id)
              ? dataProvider.allServiceTypes.firstWhere((serviceType) => serviceTypeId == serviceType.id).displayName
              : "–"
        ),
        CardField(key: "lessonType", value: FieldMetadata.lessonTypeTranslations[lessonType]),
        CardField(key: "valueOnePay", value: valueOnePay),
        CardField(key: "valueSubscriptionPay", value: valueSubscriptionPay),
        CardField(
          key: "organizationId",
          value: accessProvider.currentAuditorOrgList.any((org) => org.id == organizationId)
              ? accessProvider.currentAuditorOrgList.firstWhere((org) => org.id == organizationId).organizationName
              : "–"
        ),
      ],
    );
  }

  //<editor-fold desc="Data Methods">
  PriceOrganizationResponseDto({
    required this.id,
    required this.activatedDate,
    required this.serviceTypeId,
    required this.lessonType,
    required this.valueOnePay,
    required this.valueSubscriptionPay,
    required this.organizationId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceOrganizationResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          activatedDate == other.activatedDate &&
          serviceTypeId == other.serviceTypeId &&
          lessonType == other.lessonType &&
          valueOnePay == other.valueOnePay &&
          valueSubscriptionPay == other.valueSubscriptionPay);

  @override
  int get hashCode =>
      id.hashCode ^
      activatedDate.hashCode ^
      serviceTypeId.hashCode ^
      lessonType.hashCode ^
      valueOnePay.hashCode ^
      valueSubscriptionPay.hashCode;

  @override
  String toString() {
    return 'PriceOrganizationResponseDto{' +
        ' id: $id,' +
        ' activatedDate: $activatedDate,' +
        ' serviceTypeId: $serviceTypeId,' +
        ' lessonType: $lessonType,' +
        ' valueOnePay: $valueOnePay,' +
        ' valueSubscriptionPay: $valueSubscriptionPay,' +
        '}';
  }

  PriceOrganizationResponseDto copyWith({
    int? id,
    DateTime? activatedDate,
    int? serviceTypeId,
    String? lessonType,
    int? valueOnePay,
    int? valueSubscriptionPay,
    int? organizationId,
  }) {
    return PriceOrganizationResponseDto(
      id: id ?? this.id,
      activatedDate: activatedDate ?? this.activatedDate,
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      lessonType: lessonType ?? this.lessonType,
      valueOnePay: valueOnePay ?? this.valueOnePay,
      valueSubscriptionPay: valueSubscriptionPay ?? this.valueSubscriptionPay,
      organizationId: organizationId ?? this.organizationId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'activatedDate': this.activatedDate.toIso8601String(),
      'serviceTypeId': this.serviceTypeId,
      'lessonType': this.lessonType,
      'valueOnePay': this.valueOnePay,
      'valueSubscriptionPay': this.valueSubscriptionPay,
      'organizationId': this.organizationId,
    };
  }

  factory PriceOrganizationResponseDto.fromMap(Map<String, dynamic> map) {
    return PriceOrganizationResponseDto(
      id: map['id'] as int,
      activatedDate: DateTime.parse(map['activatedDate'] as String),
      serviceTypeId: map['serviceTypeId'] as int,
      lessonType: map['lessonType'] as String,
      valueOnePay: map['valueOnePay'] as int,
      valueSubscriptionPay: map['valueSubscriptionPay'] as int?,
      organizationId: map['organizationId'] as int,
    );
  }

  //</editor-fold>
}
