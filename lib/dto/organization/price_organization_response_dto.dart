
class PriceOrganizationResponseDto {
  int id;
  DateTime activatedDate;
  int serviceTypeId;
  String lessonType;
  int valueOnePay;
  int? valueSubscriptionPay;

  //<editor-fold desc="Data Methods">
  PriceOrganizationResponseDto({
    required this.id,
    required this.activatedDate,
    required this.serviceTypeId,
    required this.lessonType,
    required this.valueOnePay,
    required this.valueSubscriptionPay,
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
  }) {
    return PriceOrganizationResponseDto(
      id: id ?? this.id,
      activatedDate: activatedDate ?? this.activatedDate,
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      lessonType: lessonType ?? this.lessonType,
      valueOnePay: valueOnePay ?? this.valueOnePay,
      valueSubscriptionPay: valueSubscriptionPay ?? this.valueSubscriptionPay,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'activatedDate': this.activatedDate,
      'serviceTypeId': this.serviceTypeId,
      'lessonType': this.lessonType,
      'valueOnePay': this.valueOnePay,
      'valueSubscriptionPay': this.valueSubscriptionPay,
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
    );
  }

  //</editor-fold>
}