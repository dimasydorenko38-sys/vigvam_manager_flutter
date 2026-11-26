import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/user/create_access_provider_response_dto.dart';
import 'package:vigvam_manager/dto/user/role_user_response_dto.dart';
import 'package:vigvam_manager/dto/user/user_data.dart';
import 'package:vigvam_manager/service/user_api_service.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class AccessProvider extends ChangeNotifier {
  final MockData _mockData = MockData();
  final LessonsService _lessonsService = LessonsService();

  bool _isLoading = false;
  bool isDevProcess = false;
  final UserApiService _employeeApiService = UserApiService();
  int _currentIndex = 0;

  int get selectedScreenIndex => _currentIndex;

  set selectedScreenIndex(int value) {
    _currentIndex = value;
    notifyListeners();
  }

  List<String> lessonTypes = [];
  List<String> lessonStatuses = [];
  List<String> lessonCategory = [];

  void clear() {
    _userData = UserData(login: "", name: "", lastName: ""); // або пустий об'єкт
    _organizationNameList.clear();
    _userAccess.clear();
    lessonTypes.clear();
    lessonStatuses.clear();
    lessonCategory.clear();

  }

  UserData _userData = UserData(login: "", name: "", lastName: "");
  List<OrganizationNamesResponseDto> _organizationNameList = [];

  List<OrganizationNamesResponseDto> get organizationNameList => _organizationNameList;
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
    if (result == null || result.isEmpty) {
      return [VigVamConstants.pageRegistry[0].navItem, VigVamConstants.pageRegistry[1].navItem];
    }
    return result;
  }

  void updateContext(int? orgId, RoleUserResponseDto? role) {
    if (_selectedOrgId == orgId && _selectedRole == role) return; // 🛑 Зупиняємо "луну"
    _selectedOrgId = orgId;
    _selectedRole = role;
    notifyListeners();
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

    _navbarItemsByRole["EMPTY"] = [pageRegistry[0].navItem, pageRegistry[1].navItem];
    _screensByRole["EMPTY"] = [pageRegistry[0].screen, pageRegistry[1].screen];

    if (accessData.isEmpty) return;

    for (var roles in accessData.values) {
      if (roles.isEmpty) continue;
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

  Future<void> createUserProvider(BuildContext context, {bool isDevTest = false}) async {
    isDevProcess = isDevTest;
    if (_isLoading) return;
    if (_organizationNameList.isNotEmpty && !isDevTest) return;
    _isLoading = true;
    try {
      loadLessonTypes(context);
      loadLessonStatuses(context);
      loadLessonCategory(context);
      if (isDevTest) {
        _userData = _mockData.userData;
        _organizationNameList = _mockData.organizationNameList;
        _userAccess = _mockData.userAccess;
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

  Future<void> loadLessonTypes(BuildContext context) async {
    if (isDevProcess){
      lessonTypes = _mockData.lessonTypes;
    } else{
      if (lessonTypes.isEmpty) {
        lessonTypes = await _lessonsService.loadLessonTypes(context);
      }
    }
  }

  void loadLessonStatuses(BuildContext context) async {
    if(isDevProcess){
      lessonStatuses = _mockData.lessonStatuses;
    }else {
      lessonStatuses = await _lessonsService.loadLessonStatuses(context);
    }
  }

  void loadLessonCategory(BuildContext context) async {
    if(isDevProcess){
      lessonCategory = _mockData.lessonCategory;
    } else {
      lessonCategory = await _lessonsService.loadLessonCategory(context);
    }
  }
}

class ScreenAndNavBar {
  final String key;
  final Widget screen;
  final BottomNavigationBarItem navItem;

  ScreenAndNavBar({required this.key, required this.screen, required this.navItem});
}
