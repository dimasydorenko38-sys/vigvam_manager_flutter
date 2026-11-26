import 'dart:developer';

import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';

class ChildEntity {
  int id;
  String name;
  String lastName;
  String secondName;
  DateTime? birthdayDate;
  String interests;
  String requestForLessons;
  String diagnosis;
  int clientId;
  DateTime? disableDate;
  Status status;
  DateTime createdDate;

  CardDataModel toInfoCardDataModel() {
    return CardDataModel(id: id,
        isEnabled: true,
        fields: [
          CardField(key: "interests", value: interests),
          CardField(key: "requestForLessons", value: requestForLessons),
          CardField(key: "diagnosis", value: diagnosis),
        ]);
  }

  CardDataModel toUpdateCardModel () {
    return CardDataModel(id: id,
        isEnabled: true,
        fields: [
          CardField(key: "name", value: name),
          CardField(key: "lastName", value: lastName),
          CardField(key: "secondName", value: secondName),
          CardField(key: "birthdayDate", value: FieldMetadata.formatDate(birthdayDate, viewTime: false), isDatePicker: true),
        ]);
  }

  ChildEntity fromUpdateCardModel(ChildEntity entity, CardDataModel model) {
    String getValue(String key) {
      final field = model.fields.firstWhere(
            (f) => f.key == key,
        orElse: () => CardField(key: key, value: ''),
      );
      return field.value?.toString() ?? '';
    }

    entity.name = getValue("name");
    entity.lastName = getValue("lastName");
    entity.secondName = getValue("secondName");

    final birthdayRaw = getValue("birthdayDate").trim();
    entity.birthdayDate =
    birthdayRaw.isEmpty ? null : FieldMetadata.parseDate(birthdayRaw);

    return entity;
  }

//<editor-fold desc="Data Methods">


  ChildEntity({
    required this.id,
    required this.name,
    required this.lastName,
    required this.secondName,
    required this.birthdayDate,
    required this.interests,
    required this.requestForLessons,
    required this.diagnosis,
    required this.clientId,
    this.disableDate,
    required this.status,
    required this.createdDate,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is ChildEntity &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              name == other.name &&
              lastName == other.lastName &&
              secondName == other.secondName &&
              birthdayDate == other.birthdayDate &&
              interests == other.interests &&
              requestForLessons == other.requestForLessons &&
              diagnosis == other.diagnosis &&
              clientId == other.clientId &&
              disableDate == other.disableDate &&
              status == other.status &&
              createdDate == other.createdDate
          );


  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      lastName.hashCode ^
      secondName.hashCode ^
      birthdayDate.hashCode ^
      interests.hashCode ^
      requestForLessons.hashCode ^
      diagnosis.hashCode ^
      clientId.hashCode ^
      disableDate.hashCode ^
      status.hashCode ^
      createdDate.hashCode;


  @override
  String toString() {
    return 'ChildEntity{' +
        ' id: $id,' +
        ' name: $name,' +
        ' lastName: $lastName,' +
        ' secondName: $secondName,' +
        ' birthdayDate: $birthdayDate,' +
        ' interests: $interests,' +
        ' requestForLessons: $requestForLessons,' +
        ' diagnosis: $diagnosis,' +
        ' client: $clientId,' +
        ' disableDate: $disableDate,' +
        ' status: $status,' +
        ' createdDate: $createdDate,' +
        '}';
  }


  ChildEntity copyWith({
    int? id,
    String? name,
    String? lastName,
    String? secondName,
    DateTime? birthdayDate,
    String? interests,
    String? requestForLessons,
    String? diagnosis,
    int? client,
    DateTime? disableDate,
    Status? status,
    DateTime? createdDate,
  }) {
    return ChildEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      secondName: secondName ?? this.secondName,
      birthdayDate: birthdayDate ?? this.birthdayDate,
      interests: interests ?? this.interests,
      requestForLessons: requestForLessons ?? this.requestForLessons,
      diagnosis: diagnosis ?? this.diagnosis,
      clientId: client ?? this.clientId,
      disableDate: disableDate ?? this.disableDate,
      status: status ?? this.status,
      createdDate: createdDate ?? this.createdDate,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'lastName': lastName,
      'secondName': secondName,
      'birthdayDate': birthdayDate?.toIso8601String(),
      'interests': interests,
      'requestForLessons': requestForLessons,
      'diagnosis': diagnosis,
      'client': clientId,
      'disableDate': disableDate?.toIso8601String(),
      'status': status.name,
      'createdDate': createdDate.toIso8601String(),
    };
  }

  factory ChildEntity.fromMap(Map<String, dynamic> map) {
    return ChildEntity(
      id: map['id'] as int,
      name: map['name'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      secondName: map['secondName'] as String? ?? '',
      // Парсимо рядок у DateTime безпечно:
      birthdayDate: map['birthdayDate'] != null
          ? DateTime.parse(map['birthdayDate'] as String)
          : DateTime.now(), // або шматок для nullable типу, якщо дата може бути null
      interests: map['interests'] as String? ??"",
      requestForLessons: map['requestForLessons'] as String? ??"",
      diagnosis: map['diagnosis'] as String? ?? "",
      // Змінено з 'client' на 'clientId', оскільки у JSON ключ саме такий
      clientId: map['clientId'] as int,
      disableDate: map['disableDate'] != null
          ? DateTime.parse(map['disableDate'] as String)
          : null,
      status: map['status'] != null
          ? Status.values.byName(map['status'] as String) // або ваш мапінг для enum
          : Status.ENABLED,
      createdDate: map['createdDate'] != null
          ? DateTime.parse(map['createdDate'] as String)
          : DateTime.now(),
    );
  }

//</editor-fold>
}
