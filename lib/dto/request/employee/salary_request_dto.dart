class SalaryRequestDto {
  int serviceTypeId;
  int value;
  int? premiumValue;
  int? weekendValue;
  String lessonType;

  //<editor-fold desc="Data Methods">
  SalaryRequestDto({
    required this.serviceTypeId,
    required this.value,
    this.premiumValue,
    this.weekendValue,
    required this.lessonType,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalaryRequestDto &&
          runtimeType == other.runtimeType &&
          serviceTypeId == other.serviceTypeId &&
          value == other.value &&
          premiumValue == other.premiumValue &&
          weekendValue == other.weekendValue &&
          lessonType == other.lessonType);

  @override
  int get hashCode =>
      serviceTypeId.hashCode ^ value.hashCode ^ premiumValue.hashCode ^ weekendValue.hashCode ^ lessonType.hashCode;

  @override
  String toString() {
    return 'SalaryRequestDto{' +
        ' serviceTypeId: $serviceTypeId,' +
        ' value: $value,' +
        ' premiumValue: $premiumValue,' +
        ' weekendValue: $weekendValue,' +
        ' lessonType: $lessonType,' +
        '}';
  }

  SalaryRequestDto copyWith({
    int? serviceTypeId,
    int? value,
    int? premiumValue,
    int? weekendValue,
    String? lessonType,
  }) {
    return SalaryRequestDto(
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      value: value ?? this.value,
      premiumValue: premiumValue ?? this.premiumValue,
      weekendValue: weekendValue ?? this.weekendValue,
      lessonType: lessonType ?? this.lessonType,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'serviceTypeId': this.serviceTypeId,
      'value': this.value,
      'premiumValue': this.premiumValue,
      'weekendValue': this.weekendValue,
      'lessonType': this.lessonType,
    };
  }

  factory SalaryRequestDto.fromMap(Map<String, dynamic> map) {
    return SalaryRequestDto(
      serviceTypeId: map['serviceTypeId'] as int,
      value: map['value'] as int,
      premiumValue: map['premiumValue'] as int,
      weekendValue: map['weekendValue'] as int,
      lessonType: map['lessonType'] as String,
    );
  }


//</editor-fold>
}