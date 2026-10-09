import 'package:vigvam_manager/configurations/enum/status_enum.dart';

class ClientsOrganizationsEntityDto {
  int id;
  int clientId;
  int organizationId;
  DateTime? disableDate;
  Status status;
  DateTime? createdAt;
  int? createdBy;
  int? lastModifiedBy;
  DateTime? lastModifiedDate;

  //<editor-fold desc="Data Methods">
  ClientsOrganizationsEntityDto({
    required this.id,
    required this.clientId,
    required this.organizationId,
    required this.disableDate,
    required this.status,
    required this.createdAt,
    required this.createdBy,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientsOrganizationsEntityDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          clientId == other.clientId &&
          organizationId == other.organizationId &&
          disableDate == other.disableDate &&
          status == other.status &&
          createdAt == other.createdAt &&
          createdBy == other.createdBy &&
          lastModifiedBy == other.lastModifiedBy &&
          lastModifiedDate == other.lastModifiedDate);

  @override
  int get hashCode =>
      id.hashCode ^
      clientId.hashCode ^
      organizationId.hashCode ^
      disableDate.hashCode ^
      status.hashCode ^
      createdAt.hashCode ^
      createdBy.hashCode ^
      lastModifiedBy.hashCode ^
      lastModifiedDate.hashCode;

  @override
  String toString() {
    return 'ClientsOrganizationsEntityDto{' +
        ' id: $id,' +
        ' clientId: $clientId,' +
        ' organizationId: $organizationId,' +
        ' disableDate: $disableDate,' +
        ' status: $status,' +
        ' createdAt: $createdAt,' +
        ' createdBy: $createdBy,' +
        ' lastModifiedBy: $lastModifiedBy,' +
        ' lastModifiedDate: $lastModifiedDate,' +
        '}';
  }

  ClientsOrganizationsEntityDto copyWith({
    int? id,
    int? clientId,
    int? organizationId,
    DateTime? disableDate,
    Status? status,
    DateTime? createdAt,
    int? createdBy,
    int? lastModifiedBy,
    DateTime? lastModifiedDate,
  }) {
    return ClientsOrganizationsEntityDto(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      organizationId: organizationId ?? this.organizationId,
      disableDate: disableDate ?? this.disableDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      lastModifiedDate: lastModifiedDate ?? this.lastModifiedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'clientId': this.clientId,
      'organizationId': this.organizationId,
      'disableDate': this.disableDate?.toIso8601String(),
      'status': this.status.name,
      'createdAt': this.createdAt?.toIso8601String(),
      'createdBy': this.createdBy,
      'lastModifiedBy': this.lastModifiedBy,
      'lastModifiedDate': this.lastModifiedDate?.toIso8601String(),
    };
  }

  factory ClientsOrganizationsEntityDto.fromMap(Map<String, dynamic> map) {
    return ClientsOrganizationsEntityDto(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      clientId: map['clientId'] is int ? map['clientId'] as int : int.parse(map['clientId'].toString()),
      organizationId: map['organizationId'] is int ? map['organizationId'] as int : int.parse(map['organizationId'].toString()),

      // Дата відключення (необов'язкова)
      disableDate: map['disableDate'] != null
          ? DateTime.parse(map['disableDate'].toString())
          : null,

      // Безпечний парсинг Enum Status
      status: map['status'] != null
          ? Status.values.firstWhere(
            (e) => e.name.toUpperCase() == map['status'].toString().toUpperCase(),
        orElse: () => Status.values.first,
      )
          : Status.values.first,

      // Дата створення (якщо в моделі DateTime?)
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : null,

      // Безпечний парсинг числових ID, які можуть бути null
      createdBy: map['createdBy'] != null ? int.parse(map['createdBy'].toString()) : null,
      lastModifiedBy: map['lastModifiedBy'] != null ? int.parse(map['lastModifiedBy'].toString()) : null,

      // Дата останньої модифікації (якщо в моделі DateTime?)
      lastModifiedDate: map['lastModifiedDate'] != null
          ? DateTime.parse(map['lastModifiedDate'].toString())
          : null,
    );
  }

  //</editor-fold>
}