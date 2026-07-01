import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';

class EmployeeNameResponseDto {
  final int id;
  final String name;
  final String lastName;

  //<editor-fold desc="Data Methods">
  const EmployeeNameResponseDto({required this.id, required this.name, required this.lastName});

  CardDataModel toCardModel() {
    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "name", value: name),
        CardField(key: "lastName", value: lastName),
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeeNameResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          lastName == other.lastName);

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ lastName.hashCode;

  @override
  String toString() {
    return 'EmployeeNameResponseDto{' + ' id: $id,' + ' name: $name,' + ' lastName: $lastName,' + '}';
  }

  EmployeeNameResponseDto copyWith({int? id, String? name, String? lastName}) {
    return EmployeeNameResponseDto(id: id ?? this.id, name: name ?? this.name, lastName: lastName ?? this.lastName);
  }

  Map<String, dynamic> toMap() {
    return {'id': this.id, 'name': this.name, 'lastName': this.lastName};
  }

  factory EmployeeNameResponseDto.fromMap(Map<String, dynamic> map) {
    return EmployeeNameResponseDto(id: map['id'] as int, name: map['name'] as String, lastName: map['lastName'] as String);
  }

  //</editor-fold>
}
