import 'package:vigvam_manager/dto/request/employee/salary_request_dto.dart';

class CreateContractRequestDto {
  DateTime activatedDate;
  int employeeId;
  int organizationId;
  int? masterEmployee;
  String role;
  List<SalaryRequestDto> salary;

  //<editor-fold desc="Data Methods">
  CreateContractRequestDto({
    required this.activatedDate,
    required this.employeeId,
    required this.organizationId,
    this.masterEmployee,
    required this.role,
    required this.salary,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreateContractRequestDto &&
          runtimeType == other.runtimeType &&
          activatedDate == other.activatedDate &&
          employeeId == other.employeeId &&
          organizationId == other.organizationId &&
          masterEmployee == other.masterEmployee &&
          role == other.role &&
          salary == other.salary);

  @override
  int get hashCode =>
      activatedDate.hashCode ^
      employeeId.hashCode ^
      organizationId.hashCode ^
      masterEmployee.hashCode ^
      role.hashCode ^
      salary.hashCode;

  @override
  String toString() {
    return 'CreateContractRequestDto{' +
        ' activatedDate: $activatedDate,' +
        ' employeeId: $employeeId,' +
        ' organizationId: $organizationId,' +
        ' masterEmployee: $masterEmployee,' +
        ' role: $role,' +
        ' salary: $salary,' +
        '}';
  }

  CreateContractRequestDto copyWith({
    DateTime? activatedDate,
    int? employeeId,
    int? organizationId,
    int? masterEmployee,
    String? role,
    List<SalaryRequestDto>? salary,
  }) {
    return CreateContractRequestDto(
      activatedDate: activatedDate ?? this.activatedDate,
      employeeId: employeeId ?? this.employeeId,
      organizationId: organizationId ?? this.organizationId,
      masterEmployee: masterEmployee ?? this.masterEmployee,
      role: role ?? this.role,
      salary: salary ?? this.salary,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'activatedDate': this.activatedDate.toIso8601String(),
      'employeeId': this.employeeId,
      'organizationId': this.organizationId,
      'masterEmployee': this.masterEmployee,
      'role': this.role,
      'salary': this.salary.map((s) => s.toMap()).toList(),
    };
  }

  factory CreateContractRequestDto.fromMap(Map<String, dynamic> map) {
    return CreateContractRequestDto(
      activatedDate: map['activatedDate'] as DateTime,
      employeeId: map['employeeId'] as int,
      organizationId: map['organizationId'] as int,
      masterEmployee: map['masterEmployee'] as int,
      role: map['role'] as String,
      salary: map['salary'] as List<SalaryRequestDto>,
    );
  }

  //</editor-fold>
}