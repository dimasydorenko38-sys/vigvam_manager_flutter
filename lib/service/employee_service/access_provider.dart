import 'dart:developer';
import 'dart:math' hide log;

import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enam/status_enam.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/dto/user/create_access_provider_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/user_data.dart';
import 'package:vigvam_manager/service/employee_api_service.dart';

class AccessProvider extends ChangeNotifier {
  /// test Data

  List<ServiceTypeResponseDto> serviceTypes = [
    ServiceTypeResponseDto(id: 1, serviceType: "LOGOPED", displayName: "Логопе", status: Status.ENABLED),
    ServiceTypeResponseDto(id: 2, serviceType: "GROUP", displayName: "Групові", status: Status.DISABLED),
  ];


  var allAvailableTypes = ["INDIVIDUAL", "GROUP", 'TEST'];

  final orgData = OrganizationWithAllDetailsResponseDto(
    id: 1,
    organizationName: "Полтавський шлях",
    organizationCity: "Харків",
    address: "вул. Полтавський шлях, 9",
    settingLessons: {
      "INDIVIDUAL": SettingLessonsTimeResponseDto(
        lessonType: "INDIVIDUAL",
        firstHourOfWork: const TimeOfDay(hour: 10, minute: 0),
        lastHourOfWork: const TimeOfDay(hour: 18, minute: 0),
        lessonDurationMinutes: 45,
        breakDurationMinutes: 15,
      ),
      "GROUP": SettingLessonsTimeResponseDto(
        lessonType: "GROUP",
        firstHourOfWork: const TimeOfDay(hour: 09, minute: 0),
        lastHourOfWork: const TimeOfDay(hour: 18, minute: 0),
        lessonDurationMinutes: 50,
        breakDurationMinutes: 10,
      ),
    },
    // Список об'єктів для цін
    price: [
      PriceOrganizationResponseDto(
        serviceTypeId: 2,
        lessonType: "INDIVIDUAL",
        valueOnePay: 350,
        valueSubscriptionPay: 300,
        activatedDate: DateTime(2025, 3, 1, 0, 0, 0),
        id: 1,
      ),
      PriceOrganizationResponseDto(
        serviceTypeId: 2,
        lessonType: "GROUP",
        valueOnePay: 200,
        valueSubscriptionPay: 150,
        activatedDate: DateTime(2025, 3, 23, 0, 0, 0),
        id: 2, // Додав для коректності
      ),
    ],
  );

  /// test Data

  bool _isLoading = false;
  bool isDevProcess = false;
  final EmployeeApiService _employeeApiService = EmployeeApiService();

  UserData _userData = UserData(login: "", name: "", lastName: "");
  List<OrganizationNamesResponseDto> _organizationNameList = [];
  Map<int, List<RoleUserResponseDto>> _userAccess = {};

  Map<int, List<RoleUserResponseDto>> get userAccess => _userAccess;
  final Map<String, List<BottomNavigationBarItem>> _navbarItemsByRole = {
    "EMPTY": [
      VigVamConstants.pageRegistry[0].navItem, // Home
      VigVamConstants.pageRegistry[1].navItem, // Profile
    ],
  };

  final Map<String, List<Widget>> _screensByRole = {
    "EMPTY": [VigVamConstants.pageRegistry[0].screen, VigVamConstants.pageRegistry[1].screen],
  };

  int? _selectedOrgId;
  RoleUserResponseDto? _selectedRole;

  UserData get userData => _userData;

  int? get selectedOrgId => _selectedOrgId;

  RoleUserResponseDto? get selectedRole => _selectedRole;

  List<OrganizationNamesResponseDto> get currentAuditorOrgList => _organizationNameList;

  List<RoleUserResponseDto> get currentAuditorRoles {
    if (_selectedOrgId == null) return [];
    return _userAccess[_selectedOrgId] ?? [];
  }

  List<Widget> get currentScreens {
    return _screensByRole[_selectedRole?.apiName] ?? _screensByRole["EMPTY"] ?? [const Center(child: Text("Дані відсутні"))];
  }

  List<BottomNavigationBarItem> get currentNavbar {
    final result = _navbarItemsByRole[_selectedRole?.apiName] ?? _navbarItemsByRole["EMPTY"];

    // Якщо навіть EMPTY не знайшовся (що малоймовірно), повертаємо жорстко прописану базу
    if (result == null || result.isEmpty) {
      return [VigVamConstants.pageRegistry[0].navItem, VigVamConstants.pageRegistry[1].navItem];
    }
    return result;
  }

  void updateContext(int? orgId, RoleUserResponseDto? role) {
    _selectedOrgId = orgId;
    _selectedRole = role;
    notifyListeners();
  }

  void clear() {
    _userData = UserData(login: "", name: "", lastName: ""); // або пустий об'єкт
    _organizationNameList = [];
    _userAccess = {};
  }

  void setOrganization(int? orgId) {
    _selectedOrgId = orgId;
    if (orgId != null) {
      final roles = _userAccess[selectedOrgId] ?? [];
      _selectedRole = roles.isNotEmpty ? roles.first : null;
    } else {
      _selectedRole = null;
    }
    notifyListeners();
  }

  void _initializeNavigation(Map<int, List<RoleUserResponseDto>> accessData) {
    final List<ScreenAndNavBar> pageRegistry = VigVamConstants.pageRegistry;

    // 1. Очищуємо старі дані
    _navbarItemsByRole.clear();
    _screensByRole.clear();

    // 2. ВІДРАЗУ створюємо дефолтний набір.
    // Це наш "Safe Mode" — якщо циклу нижче не буде по чому ітерувати,
    // EMPTY залишиться єдиним варіантом і врятує MyNavBar від крашу.
    _navbarItemsByRole["EMPTY"] = [pageRegistry[0].navItem, pageRegistry[1].navItem];
    _screensByRole["EMPTY"] = [pageRegistry[0].screen, pageRegistry[1].screen];

    // 3. Якщо даних про доступ взагалі немає (null або пуста мапа) — виходимо.
    // EMPTY вже записано.
    if (accessData.isEmpty) return;

    // 4. Ітеруємо ролі
    for (var roles in accessData.values) {
      if (roles.isEmpty) continue; // Захист: якщо організація є, а ролей у списку 0

      for (var role in roles) {
        if (!_navbarItemsByRole.containsKey(role.apiName)) {
          List<BottomNavigationBarItem> navBarList = [];
          List<Widget> screenList = [];

          // Додаємо Головну (index 0)
          navBarList.add(pageRegistry[0].navItem);
          screenList.add(pageRegistry[0].screen);

          // Додаємо динамічні айтими
          if (role.navItems.isNotEmpty) {
            for (var navKey in role.navItems) {
              final registryItem = pageRegistry.firstWhere((element) => element.key == navKey, orElse: () => pageRegistry[0]);
              navBarList.add(registryItem.navItem);
              screenList.add(registryItem.screen);
            }
          }

          // Додаємо Налаштування (index 1)
          navBarList.add(pageRegistry[1].navItem);
          screenList.add(pageRegistry[1].screen);

          _navbarItemsByRole[role.apiName] = navBarList;
          _screensByRole[role.apiName] = screenList;
        }
      }
    }
  }

  Future<void> createUserProvider({bool isDevTest = false}) async {
    isDevProcess = isDevTest;
    if (_isLoading) return;
    if (_organizationNameList.isNotEmpty && !isDevTest) return;
    _isLoading = true;
    try {
      if (isDevTest) {
        _userData = UserData(login: "Shekera", name: "Дарʼя", lastName: "Шекера");
        _organizationNameList = [
          OrganizationNamesResponseDto(
            id: 1,
            organizationName: "VigVam Ха",
            organizationCity: "Харків",
            address: 'Полтавський шях 9'
          ),
          OrganizationNamesResponseDto(id: 2, organizationName: "Kyiv", organizationCity: "Kyiv"),
          OrganizationNamesResponseDto(id: 3, organizationName: "Kharkiv", organizationCity: "Kharkiv"),
        ];
        _userAccess = {
          1: [
            RoleUserResponseDto(
              apiName: "SUPER_ADMIN",
              displayName: "SUPER_ADMIN",
              navItems: ["Organizations", "ScheduleScreen", "ScheduleScreen"],
            ),
            RoleUserResponseDto(apiName: "TEACHER", displayName: "Спеціаліст", navItems: ["ScheduleScreen"]),
          ],
          2: [
            RoleUserResponseDto(
              apiName: "SUPER_ADMIN",
              displayName: "Super Admin",
              navItems: ["ScheduleScreen", "Organizations"],
            ),
            RoleUserResponseDto(apiName: "TEACHER", displayName: "Teacher", navItems: ["ScheduleScreen"]),
          ],
        };
      } else {
        CreateAccessProviderResponseRto createdAccessProvider = await _employeeApiService.createDataForAccessProvider();

        _userData = createdAccessProvider.userData;
        _organizationNameList = createdAccessProvider.organizationNames;
        _userAccess = createdAccessProvider.userAccess;
      }

      if (_organizationNameList.isNotEmpty) {
        setOrganization(_organizationNameList.first.id);
      } else {
        setOrganization(null);
      }

      _initializeNavigation(_userAccess);
    } catch (e) {
      log("Error in createUserProvider: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

class ScreenAndNavBar {
  final String key;
  final Widget screen;
  final BottomNavigationBarItem navItem;

  ScreenAndNavBar({required this.key, required this.screen, required this.navItem});
}
