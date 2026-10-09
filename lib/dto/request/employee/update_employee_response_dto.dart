import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/constants.dart';

import '../../../configurations/enum/status_enum.dart';

class UpdateEmployeeResponseDto {
  int id;
  String name;
  String lastName;
  String phone;
  String birthday;
  Status status;

  static UpdateEmployeeResponseDto fromCardDataModel(CardDataModel model) {
    return UpdateEmployeeResponseDto(
      id: model.id,
      name: model.fields.firstWhere((f) => f.key == "name").value,
      lastName: model.fields.firstWhere((f) => f.key == "lastName").value,
      phone: model.fields.firstWhere((f) => f.key == "phone").value,
      birthday: VigVamRefactor.formatDateForBackend(model.fields.firstWhere((f) => f.key == "birthday").value),
      status: (model.isEnabled == true) ? Status.ENABLED : Status.DISABLED,
    );
  }

  //<editor-fold desc="Data Methods">
  UpdateEmployeeResponseDto({
    required this.id,
    required this.name,
    required this.lastName,
    required this.phone,
    required this.birthday,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpdateEmployeeResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          lastName == other.lastName &&
          phone == other.phone &&
          birthday == other.birthday &&
          status == other.status);

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ lastName.hashCode ^ phone.hashCode ^ birthday.hashCode ^ status.hashCode;

  @override
  String toString() {
    return 'UpdateEmployeeResponseDto{' +
        ' id: $id,' +
        ' name: $name,' +
        ' lastName: $lastName,' +
        ' phone: $phone,' +
        ' birthday: $birthday,' +
        ' status: $status,' +
        '}';
  }

  UpdateEmployeeResponseDto copyWith({int? id, String? name, String? lastName, String? phone, String? birthday, Status? status}) {
    return UpdateEmployeeResponseDto(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      birthday: birthday ?? this.birthday,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'name': this.name,
      'lastName': this.lastName,
      'phone': this.phone,
      'birthday': VigVamRefactor.formatDateForBackend(this.birthday),
      'status': this.status.name,
    };
  }

  factory UpdateEmployeeResponseDto.fromMap(Map<String, dynamic> map) {
    return UpdateEmployeeResponseDto(
      id: map['id'] as int,
      name: map['name'] as String,
      lastName: map['lastName'] as String,
      phone: map['phone'] as String,
      birthday: map['birthday'] as String,
      status: map['status'] as Status,
    );
  }

  //</editor-fold>
}
