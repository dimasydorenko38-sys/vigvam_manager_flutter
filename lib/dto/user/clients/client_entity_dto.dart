import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/user/clients/clients_organizations_entity_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class ClientEntity {
  int id;
  String login;
  String password;
  String name;
  String phone;
  DateTime? createdDate;
  int? createdBy;
  int? lastModifiedBy;
  DateTime? lastModifiedDate;
  DateTime? disableDate;
  Status status;
  Set<ClientsOrganizationsEntityDto> organizationLinks;
  bool photoPermission;
  String source;
  RoleUser role;

  CardDataModel toViewCardDataModel(BuildContext context) {
    DataProvider dataProvider = context.read<DataProvider>();
    dataProvider.loadClientSources();

    String sourceString =
        dataProvider.clientsSource
            .cast<SourceClientResponseDto?>()
            .firstWhere((s) => s?.apiName == source, orElse: () => null)
            ?.displayName ??
        "Невідомо";

    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "login", value: login),
        CardField(key: "name", value: name),
        CardField(key: "phone", value: phone),
        CardField(key: "photoPermission", value: photoPermission.toString()),
        CardField(key: "source", value: sourceString),
      ],
    );
  }

  CardDataModel toUpdateCardDataModel(BuildContext context) {
    DataProvider dataProvider = context.read<DataProvider>();
    dataProvider.loadClientSources();

    return CardDataModel(
      isEnabled: true,
      id: id,
      fields: [
        CardField(key: "login", value: login),
        CardField(key: "name", value: name),
        CardField(key: "phone", value: phone, keyboardType: TextInputType.phone),
      ],
    );
  }

  CardDataModel toInfoContainerCardDataModel(BuildContext context) {
    DataProvider dataProvider = context.read<DataProvider>();
    dataProvider.loadClientSources();

    String sourceString =
        dataProvider.clientsSource
            .cast<SourceClientResponseDto?>()
            .firstWhere((s) => s?.apiName == source, orElse: () => null)
            ?.displayName ??
            "Невідомо";

    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "photoPermission", value: photoPermission.toString()),
        CardField(key: "source", value: sourceString),
        CardField(key: "createdDate", value: FieldMetadata.formatDate(createdDate, viewTime: false)),
        CardField(key: "disableDate", value: FieldMetadata.formatDate(disableDate, viewTime: false))

      ],
    );
  }

  ClientEntity({
    required this.id,
    required this.login,
    required this.password,
    required this.name,
    required this.phone,
    required this.createdDate,
    required this.createdBy,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    this.disableDate,
    required this.status,
    required this.organizationLinks,
    required this.photoPermission,
    required this.source,
    required this.role,
  });

  //<@override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          login == other.login &&
          password == other.password &&
          name == other.name &&
          phone == other.phone &&
          createdDate == other.createdDate &&
          createdBy == other.createdBy &&
          lastModifiedBy == other.lastModifiedBy &&
          lastModifiedDate == other.lastModifiedDate &&
          disableDate == other.disableDate &&
          status == other.status &&
          organizationLinks == other.organizationLinks &&
          photoPermission == other.photoPermission &&
          source == other.source &&
          role == other.role);

  @override
  int get hashCode =>
      id.hashCode ^
      login.hashCode ^
      password.hashCode ^
      name.hashCode ^
      phone.hashCode ^
      createdDate.hashCode ^
      createdBy.hashCode ^
      lastModifiedBy.hashCode ^
      lastModifiedDate.hashCode ^
      disableDate.hashCode ^
      status.hashCode ^
      organizationLinks.hashCode ^
      photoPermission.hashCode ^
      source.hashCode ^
      role.hashCode;

  @override
  String toString() {
    return 'ClientEntity{' +
        ' id: $id,' +
        ' login: $login,' +
        ' password: $password,' +
        ' name: $name,' +
        ' phone: $phone,' +
        ' createdDate: $createdDate,' +
        ' createdBy: $createdBy,' +
        ' lastModifiedBy: $lastModifiedBy,' +
        ' lastModifiedDate: $lastModifiedDate,' +
        ' disableDate: $disableDate,' +
        ' status: $status,' +
        ' organizationLinks: $organizationLinks,' +
        ' photoPermission: $photoPermission,' +
        ' source: $source,' +
        ' role: $role,' +
        '}';
  }

  ClientEntity copyWith({
    int? id,
    String? login,
    String? password,
    String? name,
    String? phone,
    DateTime? createdDate,
    int? createdBy,
    int? lastModifiedBy,
    DateTime? lastModifiedDate,
    DateTime? disableDate,
    Status? status,
    Set<ClientsOrganizationsEntityDto>? organizationLinks,
    bool? photoPermission,
    String? source,
    RoleUser? role,
  }) {
    return ClientEntity(
      id: id ?? this.id,
      login: login ?? this.login,
      password: password ?? this.password,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      createdDate: createdDate ?? this.createdDate,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      lastModifiedDate: lastModifiedDate ?? this.lastModifiedDate,
      disableDate: disableDate ?? this.disableDate,
      status: status ?? this.status,
      organizationLinks: organizationLinks ?? this.organizationLinks,
      photoPermission: photoPermission ?? this.photoPermission,
      source: source ?? this.source,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'login': this.login,
      'password': this.password,
      'name': this.name,
      'phone': this.phone,
      'createdDate': this.createdDate,
      'createdBy': this.createdBy,
      'lastModifiedBy': this.lastModifiedBy,
      'lastModifiedDate': this.lastModifiedDate,
      'disableDate': this.disableDate,
      'status': this.status.name,
      'organizationLinks': this.organizationLinks.map((e) => e.toMap()).toList(),
      'photoPermission': this.photoPermission,
      'source': this.source,
      'role': this.role.name,
    };
  }

  factory ClientEntity.fromMap(Map<String, dynamic> map) {
    return ClientEntity(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      login: map['login'] as String? ?? '',
      password: map['password'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',

      // Дата створення
      createdDate: map['createdDate'] != null ? DateTime.parse(map['createdDate'].toString()) : null,

      // Безпечний парсинг опціональних числових ID
      createdBy: map['createdBy'] != null ? int.parse(map['createdBy'].toString()) : null,
      lastModifiedBy: map['lastModifiedBy'] != null ? int.parse(map['lastModifiedBy'].toString()) : null,

      // Дата останньої модифікації
      lastModifiedDate: map['lastModifiedDate'] != null ? DateTime.parse(map['lastModifiedDate'].toString()) : null,

      // Дата відключення (необов'язкова, типу DateTime?)
      disableDate: map['disableDate'] != null ? DateTime.parse(map['disableDate'].toString()) : null,

      // Безпечний парсинг Status Enum
      status: map['status'] != null
          ? Status.values.firstWhere(
              (e) => e.name.toUpperCase() == map['status'].toString().toUpperCase(),
              orElse: () => Status.values.first,
            )
          : Status.values.first,

      // Безпечне мапування списку JSON-об'єктів у Set<ClientsOrganizationsEntityDto>
      organizationLinks: map['organizationLinks'] != null
          ? (map['organizationLinks'] as List)
                .map((e) => ClientsOrganizationsEntityDto.fromMap(e as Map<String, dynamic>))
                .toSet()
          : <ClientsOrganizationsEntityDto>{},

      photoPermission: map['photoPermission'] as bool? ?? false,
      source: map['source'] as String? ?? '',

      // Безпечний парсинг RoleUser Enum
      role: map['role'] != null
          ? RoleUser.values.firstWhere(
              (e) => e.name.toUpperCase() == map['role'].toString().toUpperCase(),
              orElse: () => RoleUser.values.first,
            )
          : RoleUser.values.first,
    );
  }

  //</editor-fold>
}
