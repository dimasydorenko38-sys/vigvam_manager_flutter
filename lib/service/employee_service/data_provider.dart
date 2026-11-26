import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/source_client_response_dto.dart';
import 'package:vigvam_manager/service/auth_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/client_services/child_api_service.dart';
import 'package:vigvam_manager/service/employee_service/client_services/client_api_service.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';
import 'package:vigvam_manager/service/employee_service/organization/service-type_api_service.dart';

class DataProvider extends ChangeNotifier {
  final AccessProvider accessProvider;

  DataProvider({required this.accessProvider});

  final MockData _mockData = MockData();
  final OrganizationService organizationService = OrganizationService();
  final ServiceTypeApiService _serviceTypeApiService = ServiceTypeApiService();
  final EmployeeApiService _employeeApiService = EmployeeApiService();
  final ChildApiService _childApiService = ChildApiService();
  final ClientApiService _clientApiService = ClientApiService();
  final AuthService _authService = AuthService();

  bool isLoading = false;

  List<PriceOrganizationResponseDto> priceList = [];
  List<ServiceTypeResponseDto> _allServiceTypes = [];
  Map<int, ServiceTypeResponseDto> activeServiceTypes = {};
  Map<int, Map<int, EmployeeNameResponseDto>> employeeNamesByOrgMap = {};
  Map<int, List<EmployeeEntity>> allEmployeeEntityByOrgMap = {};
  Set<EmployeeEntity> allEmployeeEntity = {};
  String masterNameData = "Не вдалось завантажити";
  List<SourceClientResponseDto> clientsSource = [];
  Map<int, List<ClientEntity>> activeClientsMap = {};
  List<ClientEntity> allClients = [];
  Map<int, Map<int, ChildEntity>> activeChildrenMap = {};
  LessonResponseDto? copyLesson;
  PlanningLessonResponseDto? copyPlanLesson;

  List<ChildEntity> get getActiveChildren => activeChildrenMap[accessProvider.selectedOrgId]?.values.toList() ?? [];

  String getChildName(int? childId) {
    if (childId == 0) return '';
    final child = activeChildrenMap[accessProvider.selectedOrgId]?[childId];
    if (child == null) return "ID: ${childId.toString()}";
    final initialName = child.name.isNotEmpty ? '${child.name[0]}.' : '';
    final initialSecondName = child.secondName.isNotEmpty ? '${child.secondName[0]}.' : '';
    return '$initialName$initialSecondName ${child.lastName}'; // Наприклад: "К. Мохарєва"
  }

  List<EmployeeNameResponseDto> getEmployeeNamesByOrg(int? orgId) {
    if (orgId == null) return [];
    Map<int, EmployeeNameResponseDto> map = employeeNamesByOrgMap[orgId] ?? {};
    return map.values.toList();
  }

  String getEmployeeNameById(int id) {
    final employeesList = employeeNamesByOrgMap[accessProvider.selectedOrgId];
    if (employeesList == null) {
      return "ID: ${id.toString()}";
    }
    EmployeeNameResponseDto? emp = employeesList[id];
    return emp == null ? "ID: ${id.toString()}" : "${emp.lastName} ${emp.name}";
  }

  List<ServiceTypeResponseDto> getActiveServiceTypes() => activeServiceTypes.values.toList();

  List<ServiceTypeResponseDto> get allServiceTypes => _allServiceTypes;

  ServiceTypeResponseDto? getServiceType(int id) {
    loadAllServiceType();
    return _allServiceTypes.firstWhereOrNull((s) => s.id == id);
  }

  void clear() {
    priceList.clear();
    allServiceTypes.clear();
    activeServiceTypes.clear();
    employeeNamesByOrgMap.clear();
    allEmployeeEntityByOrgMap.clear();
    masterNameData = "Не вдалось завантажити";
    activeChildrenMap.clear();
    clientsSource.clear();
    activeClientsMap.clear();
    allClients.clear();

    log("Clear DataProvider");
    isLoading = false;
  }

  void forceStopLoading() {
    if (isLoading) {
      isLoading = false;
      log("⚠️ Лоадер примусово зупинено користувачем");
      notifyListeners();
    }
  }

  Future<bool> loadAllServiceType() async {
    if (_allServiceTypes.isNotEmpty) return true;
    if (isLoading) return true;
    if (accessProvider.isDevProcess) {
      _allServiceTypes = List.from(_mockData.allServiceTypes);
      log("!!! load MOCK service");
      return true;
    }

    if (_allServiceTypes.isEmpty && !isLoading) {
      isLoading = true;
      try {
        _allServiceTypes = await _serviceTypeApiService.getAllServiceType();
        activeServiceTypes
          ..clear()
          ..addEntries(_allServiceTypes.where((s) => s.status == Status.ENABLED).map((s) => MapEntry(s.id, s)));
        isLoading = false;
        notifyListeners();
        return true;
      } catch (e) {
        log("$e");
        isLoading = false;
        return false;
      }
    }
    isLoading = false;
    return false;
  }

  Future<bool> loadActiveServiceType() async {
    if (activeServiceTypes.isNotEmpty) return true;

    if (accessProvider.isDevProcess) {
      activeServiceTypes
        ..clear()
        ..addEntries(MockData().allServiceTypes.where((s) => s.status == Status.ENABLED).map((s) => MapEntry(s.id, s)));      return true;
    }
    if (isLoading) return true;
    isLoading = true;
    try {
      log("!!! Try load active ServiceType");
      List<ServiceTypeResponseDto> list = await _serviceTypeApiService.getActiveServiceType();
      activeServiceTypes
        ..clear()
        ..addEntries(list.where((s) => s.status == Status.ENABLED).map((s) => MapEntry(s.id, s)));
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      log("Помилка завантаження послуг: $e");
      return false; // Повертаємо false ТІЛЬКИ якщо дійсно сталась помилка
    }
  }

  Future<bool> loadEmployeeNamesByOrg(int? orgId) async {
    if (orgId == null) {
      log("Помилка: orgId дорівнює null");
      return false;
    }
    final existingList = employeeNamesByOrgMap[orgId];
    if (existingList != null && existingList.isNotEmpty && !isLoading) {
      log("Список імен спеціалістів вже існує, завантаження не потрібне");
      return true;
    }
    if (accessProvider.isDevProcess) {
      employeeNamesByOrgMap[orgId] = {for (final emp in MockData().employeeNamesList) emp.id: emp};
      return true;
    }
    try {
      isLoading = true;
      final List<EmployeeNameResponseDto> result = await _employeeApiService.getActiveEmployeeNamesByOrgId(orgId);
      employeeNamesByOrgMap[orgId] = {for (final emp in result) emp.id: emp};
      log("імена спеціалістів $orgId успішно записані в мапу.");
      notifyListeners();
      return true;
    } catch (e) {
      log("Помилка при оновленні мапи: $e");
      return false;
    } finally {
      isLoading = false;
    }
  }

  Future<bool> loadAllEmployeeByOrg(int? orgId) async {
    if (accessProvider.isDevProcess) {
      allEmployeeEntityByOrgMap = _mockData.allEmployeeEntityByOrgMap;
    }
    if (orgId == null) {
      log("Помилка: orgId дорівнює null");
      return false;
    }
    final existingList = allEmployeeEntityByOrgMap[orgId];
    if (existingList != null && existingList.isNotEmpty && !isLoading) {
      log("Список імен організації вже існує, завантаження не потрібне");
      return true;
    }
    try {
      isLoading = true;
      List<EmployeeEntity> result = [];
      if (orgId == 0) {
        result = await _employeeApiService.getEmployeeWithOutContract();
        allEmployeeEntityByOrgMap[0] = result;
        notifyListeners();
      } else {
        result = await _employeeApiService.getAllEmployeeByOrgId(orgId);
        allEmployeeEntityByOrgMap[orgId] = result;
        notifyListeners();
      }
      isLoading = false;
      log("Дані для організації $orgId успішно записані в мапу.");
      return true;
    } catch (e) {
      log("Помилка при оновленні мапи: $e");
      return false;
    }
  }

  Future<void> loadMasterName(int? masterEmployee) async {
    if (masterEmployee != null && !isLoading) {
      isLoading = true;

      try {
        final masterDto = await _employeeApiService.getEmployeeName(masterEmployee);
        isLoading = false;
        if (masterDto != null) {
          masterNameData = "${masterDto.lastName} ${masterDto.name} (ID: ${masterDto.id})";
        }
        notifyListeners();
      } catch (e) {
        log("$e");
      }
    }
  }

  Future<bool> loadPiceList(List<int> organizationIdList) async {
    if (accessProvider.isDevProcess) {
      priceList = MockData().prices;
      _allServiceTypes = MockData().allServiceTypes;
    }
    if (priceList.isNotEmpty) {
      log("Price List exist in Provider");
      return true;
    } else {
      try {
        priceList = await organizationService.getActualPrices(organizationIdList);
        notifyListeners();
        return true;
      } catch (e) {
        log("$e");
        return false;
      }
    }
  }

  Set<EmployeeEntity> getAllEmployeeEntity() {
    loadAllEmployeeByOrg(accessProvider.selectedOrgId!);
    return allEmployeeEntityByOrgMap.values.expand((list) => list).toSet();
  }

  Future<bool> loadAllEmployeeEntity() async {
    if (accessProvider.isDevProcess) {
      allEmployeeEntity = MockData().allEmployeeEntityByOrgMap.values.expand((list) => list).toSet();
      return true;
    }
    if (allEmployeeEntity.isEmpty) {
      try {
        allEmployeeEntity = await _employeeApiService.getAllEmployeeEntity();
        notifyListeners();
        return true;
      } catch (e) {
        log("$e");
        return false;
      }
    } else {
      isLoading = false;
      log("Список персоналу вже завантажений, запит не потрібен");
      return true;
    }
  }

  Future<bool> loadActiveChildrenByOrg(int? orgId) async {
    if (orgId == null || isLoading) return false;

    if (accessProvider.isDevProcess) {
      activeChildrenMap.putIfAbsent(orgId, () => {});
      if (activeChildrenMap[orgId]!.isNotEmpty) return true;
      activeChildrenMap[orgId] = {for (var child in MockData().children) child.id: child};
      return true;
    }
    activeChildrenMap.putIfAbsent(orgId, () => {});
    if (activeChildrenMap[orgId]!.isNotEmpty) {
      log("Завантаження дітей для організації ID: $orgId не потребується (дані вже є в кеші)");
      return true;
    }
    isLoading = true;
    try {
      List<ChildEntity> children = await _childApiService.getActiveChildrenByOrg(orgId);
      if (children.isNotEmpty) {
        Map<int, ChildEntity> childrenMap = {for (var child in children) child.id: child};
        activeChildrenMap[orgId] = childrenMap;
      } else {
        activeChildrenMap[orgId] = {};
      }
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log("$e");
      isLoading = false;
      return false;
    }
  }

  Future<bool> loadClientSources() async {
    if (clientsSource.isNotEmpty) return true;
    if (accessProvider.isDevProcess) {
      clientsSource.addAll(MockData().clientsSource);
      return true;
    }
    isLoading = true;
    try {
      clientsSource = await _authService.getAllSourceClient();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log("e");
      isLoading = false;
      return false;
    }
  }

  Future<bool> loadActiveClientByOrg(int? selectedOrgId) async {
    if (selectedOrgId == null || isLoading) return false;

    if (accessProvider.isDevProcess) {
      activeClientsMap.putIfAbsent(selectedOrgId, () => []);
      activeClientsMap[selectedOrgId]!.clear();
      activeClientsMap[selectedOrgId]!.addAll(MockData().clientsEntities);
      log("Mock clientsList is load");
      return true;
    }

    activeClientsMap.putIfAbsent(selectedOrgId, () => []);
    if (activeClientsMap[selectedOrgId]!.isNotEmpty) {
      log("Завантаження списку клієнтів не потребується (дані вже є)");
      return true;
    }
    isLoading = true;
    try {
      List<ClientEntity> fetchedClients = await _clientApiService.getActiveByOrg(selectedOrgId);
      activeClientsMap[selectedOrgId] = fetchedClients;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      log("Помилка завантаження клієнтів по організації ІD: $selectedOrgId  -> $e");
      isLoading = false;
      return false;
    }
  }

  Future<bool> loadAllClients() async {
    if (accessProvider.isDevProcess) {
      allClients = MockData().clientsEntities;
      return true;
    }
    isLoading = true;
    try {
      allClients = await _clientApiService.getAllClients();
      notifyListeners();
      return true;
    } catch (e) {
      log("Помилка в loadAllClients: $e");
      return false;
    } finally {
      isLoading = false;
    }
  }
}
