import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class EmployeeEntity {
  int id;
  String login;
  String password;
  String name;
  String lastName;
  DateTime birthday;
  String phone;
  DateTime createdDate;
  int createdBy;
  int lastModifiedBy;
  DateTime disableDate;
  Status status;

  CardDataModel toCardDataModelAllData(BuildContext context) {
    final DataProvider dataProvider = context.read<DataProvider>();
    final AccessProvider accessProvider = context.read<AccessProvider>();
    dataProvider.loadEmployeeNamesByOrg(accessProvider.selectedOrgId);
    final List<EmployeeNameResponseDto> employeeList =
        dataProvider.employeeNamesByOrgMap[accessProvider.selectedOrgId] ?? [];

    String getEmployeeFullName(int id) {
      try {
        final employee = employeeList.firstWhere((e) => e.id == id);
        return "${employee.lastName} ${employee.name}";
      }catch(e){
        return "ID: ${id.toString()}";
      }
    }

    return CardDataModel(
      id: id,
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(key: "login", value: login),
        CardField(key: "password", value: password),
        CardField(key: "name", value: name),
        CardField(key: "lastName", value: lastName),
        CardField(key: "birthday", value: FieldMetadata.formatDate(birthday), isDatePicker: true),
        CardField(key: "phone", value: phone, keyboardType: TextInputType.number),
        CardField(key: "createdDate", value: FieldMetadata.formatDate(createdDate)),
        CardField(key: "createdBy", value: getEmployeeFullName(createdBy)),
        CardField(key: "lastModifiedBy", value: getEmployeeFullName(lastModifiedBy)),
        CardField(key: "disableDate", value: FieldMetadata.formatDate(disableDate)),
        CardField(key: "status", value: status.name),
      ],
    );
  }

  CardDataModel toCardDataModelForTable(BuildContext context) {
    final DataProvider dataProvider = context.read<DataProvider>();
    final AccessProvider accessProvider = context.read<AccessProvider>();
    dataProvider.loadAllEmployeeByOrg(accessProvider.selectedOrgId);
    final List<EmployeeEntity> employeeList =
        dataProvider.allEmployeeEntityByOrgMap[accessProvider.selectedOrgId] ?? [];

    String getEmployeeFullName(int id) {
      try {
        final employee = employeeList.firstWhere((e) => e.id == id);
        return "${employee.lastName} ${employee.name}";
      }catch(e){
        return "ID: ${id.toString()}";
      }
    }

    return CardDataModel(
      id: id,
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(key: "lastName", value: lastName),
        CardField(key: "name", value: name),
        CardField(key: "phone", value: phone, keyboardType: TextInputType.number),
        CardField(key: "status", value: status.name),
        CardField(key: "createdDate", value: FieldMetadata.formatDate(createdDate)),
        CardField(key: "disableDate", value: FieldMetadata.formatDate(disableDate)),
      ],
    );
  }

  CardDataModel toCardDataModelForUpdate() {

    return CardDataModel(
      id: id,
      // isEnabled: status.name == "ENABLED",
      fields: [

        CardField(key: "name", value: name),
        CardField(key: "lastName", value: lastName),
        CardField(key: "birthday", value: FieldMetadata.formatDate(birthday), isDatePicker: true),
        CardField(key: "phone", value: phone, keyboardType: TextInputType.phone),
      ],
    );
  }

  CardDataModel toCardDataModelForUpdateByAdmin() {

    return CardDataModel(
      id: id,
      isEnabled: status.name == "ENABLED",
      fields: [
        CardField(key: "login", value: login),
        CardField(key: "password", value: password),
        CardField(key: "name", value: name),
        CardField(key: "lastName", value: lastName),
        CardField(key: "birthday", value: FieldMetadata.formatDate(birthday), isDatePicker: true),
        CardField(key: "phone", value: phone, keyboardType: TextInputType.phone),
      ],
    );
  }

  //<editor-fold desc="Data Methods">
  EmployeeEntity({
    required this.id,
    required this.login,
    required this.password,
    required this.name,
    required this.lastName,
    required this.birthday,
    required this.phone,
    required this.createdDate,
    required this.createdBy,
    required this.lastModifiedBy,
    required this.disableDate,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeeEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          login == other.login &&
          name == other.name &&
          lastName == other.lastName &&
          birthday == other.birthday &&
          phone == other.phone &&
          createdDate == other.createdDate &&
          createdBy == other.createdBy &&
          lastModifiedBy == other.lastModifiedBy &&
          disableDate == other.disableDate &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      login.hashCode ^
      name.hashCode ^
      lastName.hashCode ^
      birthday.hashCode ^
      phone.hashCode ^
      createdDate.hashCode ^
      createdBy.hashCode ^
      lastModifiedBy.hashCode ^
      disableDate.hashCode ^
      status.hashCode;

  @override
  String toString() {
    return 'EmployeeEntity{' +
        ' id: $id,' +
        ' login: $login,' +
        ' name: $name,' +
        ' lastName: $lastName,' +
        ' birthday: $birthday,' +
        ' phone: $phone,' +
        ' createdDate: $createdDate,' +
        ' createdBy: $createdBy,' +
        ' lastModifiedBy: $lastModifiedBy,' +
        ' disableDate: $disableDate,' +
        ' status: $status,' +
        '}';
  }

  EmployeeEntity copyWith({
    int? id,
    String? login,
    String? password,
    String? name,
    String? lastName,
    DateTime? birthday,
    String? phone,
    DateTime? createdDate,
    int? createdBy,
    int? lastModifiedBy,
    DateTime? disableDate,
    Status? status,
  }) {
    return EmployeeEntity(
      id: id ?? this.id,
      login: login ?? this.login,
      password: password ?? this.password,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      birthday: birthday ?? this.birthday,
      phone: phone ?? this.phone,
      createdDate: createdDate ?? this.createdDate,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      disableDate: disableDate ?? this.disableDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'login': this.login,
      'name': this.name,
      'lastName': this.lastName,
      'birthday': this.birthday,
      'phone': this.phone,
      'createdDate': this.createdDate,
      'createdBy': this.createdBy,
      'lastModifiedBy': this.lastModifiedBy,
      'disableDate': this.disableDate,
      'status': this.status,
    };
  }

  factory EmployeeEntity.fromMap(Map<String, dynamic> map) {
    return EmployeeEntity(
      id: map['id'] as int,
      login: map['login'],
      password: map['password'],
      name: map['name'],
      lastName: map['lastName'],
      birthday: map['birthday'] != null
          ? DateTime.parse(map['birthday'] as String)
          : DateTime.now().copyWith(year: 1111, day: 11, month: 11), // або якесь значення за замовчуванням
      phone: map['phone'] ?? "–",
      createdDate: map['createdDate'] != null
          ? DateTime.parse(map['createdDate'] as String)
          : DateTime.now().copyWith(year: 1111, day: 11, month: 11),
      createdBy: map['createdBy'] as int? ?? 0,
      lastModifiedBy: map['lastModifiedBy'] as int? ?? 0,
      disableDate: map['disableDate'] != null
          ? DateTime.parse(map['disableDate'] as String)
          : DateTime.now().copyWith(year: 1111, day: 11, month: 11),
      // Статус потребує обробки через Enum.values.byName або перевірку
      status: Status.values.byName(map['status'] ?? "DISABLED"),
    );
  }

  //</editor-fold>
}
