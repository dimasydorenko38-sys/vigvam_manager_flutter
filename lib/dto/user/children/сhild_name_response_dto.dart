import 'package:vigvam_manager/configurations/enum/status_enum.dart';

class ChildNameResponseDto {
  int id;
  String name;
  String lastName;
  String secondName;
  DateTime birthdayDate;
  Status status;

  //<editor-fold desc="Data Methods">
  ChildNameResponseDto({
    required this.id,
    required this.name,
    required this.lastName,
    required this.secondName,
    required this.birthdayDate,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChildNameResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          lastName == other.lastName &&
          secondName == other.secondName &&
          birthdayDate == other.birthdayDate &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^ name.hashCode ^ lastName.hashCode ^ secondName.hashCode ^ birthdayDate.hashCode ^ status.hashCode;

  @override
  String toString() {
    return 'ChildNameResponseDto{' +
        ' id: $id,' +
        ' name: $name,' +
        ' lastName: $lastName,' +
        ' secondName: $secondName,' +
        ' birthdayDate: $birthdayDate,' +
        ' status: $status,' +
        '}';
  }

  ChildNameResponseDto copyWith({
    int? id,
    String? name,
    String? lastName,
    String? secondName,
    DateTime? birthdayDate,
    Status? status,
  }) {
    return ChildNameResponseDto(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      secondName: secondName ?? this.secondName,
      birthdayDate: birthdayDate ?? this.birthdayDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'name': this.name,
      'lastName': this.lastName,
      'secondName': this.secondName,
      'birthdayDate': this.birthdayDate,
      'status': this.status,
    };
  }

  factory ChildNameResponseDto.fromMap(Map<String, dynamic> map) {
    return ChildNameResponseDto(
      id: map['id'] as int,
      name: map['name'] as String,
      lastName: map['lastName'] as String,
      secondName: map['secondName'] ?? '', // Захист від null, якщо поля немає

      // Конвертація дати з рядка (або перевірка на null)
      birthdayDate: map['birthdayDate'] != null
          ? DateTime.parse(map['birthdayDate'] as String)
          : DateTime.now(), // або поміняй на дефолтне значення, якщо дата обов'язкова

      // Конвертація Enum зі сторінки (наприклад, за назвою або індексом)
      status: map['status'] != null
          ? Status.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => Status.values.first, // значення за замовчуванням, якщо не знайдено
      )
          : Status.values.first,
    );
  }

  //</editor-fold>
}