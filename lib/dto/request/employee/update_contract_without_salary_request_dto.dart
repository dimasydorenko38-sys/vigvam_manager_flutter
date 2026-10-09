import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';

class UpdateContractWithOutSalaryRequestDto {
  int id;
  int? masterEmployee;
  String role;
  Status status;

  static UpdateContractWithOutSalaryRequestDto fromCardModel(CardDataModel model) {
    final rawValue = model.fields.firstWhereOrNull((f) => f.key == "masterEmployee")?.value;
    log("DEBAG => $rawValue");
    int? masterId;
    if (rawValue != null) {
      if (rawValue is int) {
        masterId = rawValue;
      } else {
        masterId = int.tryParse(rawValue.toString());
      }
    }
    log("DEBAG => ${masterId.toString()}");
    return UpdateContractWithOutSalaryRequestDto(
      id: model.id,
      masterEmployee: masterId,
      role: model.fields
          .firstWhereOrNull((f) => f.key == 'role')
          ?.value,
      status: (model.isEnabled == true) ? Status.ENABLED : Status.DISABLED ,
    );
  }

  //<editor-fold desc="Data Methods">
  UpdateContractWithOutSalaryRequestDto({
    required this.id,
    this.masterEmployee,
    required this.role,
    required this.status,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is UpdateContractWithOutSalaryRequestDto &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              masterEmployee == other.masterEmployee &&
              role == other.role &&
              status == other.status
          );


  @override
  int get hashCode =>
      id.hashCode ^
      masterEmployee.hashCode ^
      role.hashCode ^
      status.hashCode;


  @override
  String toString() {
    return 'UpdateContractWithOutSalaryRequestDto{' +
        ' id: $id,' +
        ' masterEmployee: $masterEmployee,' +
        ' role: $role,' +
        ' status: $status,' +
        '}';
  }


  UpdateContractWithOutSalaryRequestDto copyWith({
    int? id,
    int? masterEmployee,
    String? role,
    Status? status,
  }) {
    return UpdateContractWithOutSalaryRequestDto(
      id: id ?? this.id,
      masterEmployee: masterEmployee ?? this.masterEmployee,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'masterEmployee': this.masterEmployee,
      'role': this.role.contains('.') ? this.role.split('.').last : this.role,
      'status': (this.status as Enum).name,
    };
  }

  factory UpdateContractWithOutSalaryRequestDto.fromMap(Map<String, dynamic> map) {
    return UpdateContractWithOutSalaryRequestDto(
      id: map['id'] as int,
      masterEmployee: map['masterEmployee'] as int,
      role: map['role'] as String,
      status: map['status'] as Status,
    );
  }


//</editor-fold>
}