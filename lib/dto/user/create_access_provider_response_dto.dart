
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/user_data.dart';

class CreateAccessProviderResponseRto {
  final UserData userData;
  final List<OrganizationNamesResponseDto> organizationNames;
  final Map<int, List<RoleUserResponseDto>> userAccess;

  //<editor-fold desc="Data Methods">
  const CreateAccessProviderResponseRto({
    required this.userData,
    required this.organizationNames,
    required this.userAccess,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is CreateAccessProviderResponseRto &&
              runtimeType == other.runtimeType &&
              userData == other.userData &&
              organizationNames == other.organizationNames &&
              userAccess == other.userAccess
          );


  @override
  int get hashCode =>
      userData.hashCode ^
      organizationNames.hashCode ^
      userAccess.hashCode;


  @override
  String toString() {
    return 'CreateAccessProviderResponseRto{' +
        ' userData: $userData,' +
        ' organizationNames: $organizationNames,' +
        ' userAccess: $userAccess,' +
        '}';
  }


  CreateAccessProviderResponseRto copyWith({
    UserData? userData,
    List<OrganizationNamesResponseDto>? organizationNames,
    Map<int, List<RoleUserResponseDto>>? userAccess,
  }) {
    return CreateAccessProviderResponseRto(
      userData: userData ?? this.userData,
      organizationNames: organizationNames ?? this.organizationNames,
      userAccess: userAccess ?? this.userAccess,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'userData': this.userData,
      'organizationNames': this.organizationNames,
      'userAccess': this.userAccess,
    };
  }

  factory CreateAccessProviderResponseRto.fromMap(Map<String, dynamic> map) {
    // 1. Безпечно парсимо UserData. Якщо його немає - створюємо "пустий" об'єкт
    // (За умови, що у UserData є конструктор з дефолтними значеннями або empty)
    final userDataRaw = map['userData'] as Map<String, dynamic>?;
    final userData = userDataRaw != null
        ? UserData.fromMap(userDataRaw)
        : const UserData(login: '', name: '', lastName: ''); // твої дефолтні значення

    // 2. Безпечно парсимо список організацій
    // dynamic? дозволяє прийняти null, а ?? [] гарантує пустий список
    final List<dynamic> orgListRaw = map['organizationNames'] as List<dynamic>? ?? [];
    final organizationNames = orgListRaw
        .where((e) => e != null) // на випадок якщо в списку є null: [null, {...}]
        .map((e) => OrganizationNamesResponseDto.fromMap(e as Map<String, dynamic>))
        .toList();

    // 3. Безпечно парсимо мапу userAccess
    final Map<String, dynamic> rawAccess = map['userAccess'] as Map<String, dynamic>? ?? {};
    final Map<int, List<RoleUserResponseDto>> parsedAccess = {};

    rawAccess.forEach((key, value) {
      // tryParse безпечніший за parse, якщо ключ прийде не як число
      final int? intOrgId = int.tryParse(key);

      if (intOrgId != null && value is List) {
        final roles = value
            .where((r) => r != null)
            .map((r) => RoleUserResponseDto.fromMap(r as Map<String, dynamic>))
            .toList();
        parsedAccess[intOrgId] = roles;
      }
    });

    return CreateAccessProviderResponseRto(
      userData: userData,
      organizationNames: organizationNames,
      userAccess: parsedAccess,
    );
  }


//</editor-fold>
}