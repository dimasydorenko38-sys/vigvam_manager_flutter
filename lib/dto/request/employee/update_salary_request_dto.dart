import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/dto/request/employee/salary_request_dto.dart';

class UpdateSalaryRequestDto {
  int contractId;
  String activatedDate;
  List<SalaryRequestDto> salary;

  //<editor-fold desc="Data Methods">
  UpdateSalaryRequestDto({
    required this.contractId,
    required this.activatedDate,
    required this.salary,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is UpdateSalaryRequestDto &&
              runtimeType == other.runtimeType &&
              contractId == other.contractId &&
              activatedDate == other.activatedDate &&
              salary == other.salary
          );


  @override
  int get hashCode =>
      contractId.hashCode ^
      activatedDate.hashCode ^
      salary.hashCode;


  @override
  String toString() {
    return 'UpdateSalaryRequestDto{' +
        ' contractId: $contractId,' +
        ' activatedDate: $activatedDate,' +
        ' salary: $salary,' +
        '}';
  }


  UpdateSalaryRequestDto copyWith({
    int? contractId,
    String? activatedDate,
    List<SalaryRequestDto>? salary,
  }) {
    return UpdateSalaryRequestDto(
      contractId: contractId ?? this.contractId,
      activatedDate: activatedDate ?? this.activatedDate,
      salary: salary ?? this.salary,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'contractId': this.contractId,
      'activatedDate': DateTime.parse(this.activatedDate).toIso8601String(),
      'salary': this.salary.map((s) => s.toMap()).toList(),
    };
  }

  factory UpdateSalaryRequestDto.fromMap(Map<String, dynamic> map) {
    return UpdateSalaryRequestDto(
      contractId: map['contractId'] as int,
      activatedDate: map['activatedDate'] as String,
      salary: map['salary'] as List<SalaryRequestDto>,
    );
  }


//</editor-fold>
}
