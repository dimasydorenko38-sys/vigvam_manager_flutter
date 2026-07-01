import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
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

  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<PriceOrganizationResponseDto> _priceList = [];
  List<ServiceTypeResponseDto> _allServiceTypes = [];
  List<ServiceTypeResponseDto> _activeServiceTypes = [];
  Map<int, List<EmployeeNameResponseDto>> employeeActiveNamesByOrgMap = {};
  Map<int, List<EmployeeEntity>> allEmployeeNamesByOrgMap = {};
  String masterNameData = "Не вдалось завантажити";

  List<ServiceTypeResponseDto> get activeServiceTypes => _activeServiceTypes;

  List<PriceOrganizationResponseDto> get priceList => _priceList;

  set priceList(List<PriceOrganizationResponseDto> value) {
    _priceList = value;
  }

  List<ServiceTypeResponseDto> get allServiceTypes => _allServiceTypes;

  // set allServiceTypes(List<ServiceTypeResponseDto> value) {
  //   _allServiceTypes = value;
  // }

  void clear() {
    priceList.clear();
    allServiceTypes.clear();
    activeServiceTypes.clear();
    employeeActiveNamesByOrgMap.clear();
    masterNameData = "Не вдалось завантажити";

    _isLoading = false;
  }

  Future<bool> loadAllServiceType() async {
    if (_allServiceTypes.isNotEmpty) return true;
    if (_isLoading) return true;
    if (accessProvider.isDevProcess) {
      _allServiceTypes = _mockData.allServiceTypes;
      return true;
    }

    if (_allServiceTypes.isEmpty && !_isLoading) {
      _isLoading = true;
      try {
        _allServiceTypes = await _serviceTypeApiService.getAllServiceType();
        _isLoading = false;
        return true;
      } catch (e) {
        log("$e");
        _isLoading = false;
        return false;
      }
    }
    _isLoading = false;
    return false;
  }

  Future<bool> loadActiveServiceType() async {
    // 1. Якщо дані вже є — повертаємо true (все добре, дані готові)
    if (_activeServiceTypes.isNotEmpty) return true;

    if (accessProvider.isDevProcess) {
      _activeServiceTypes = _mockData.allServiceTypes;
      return true;
    }

    // 2. Якщо вже завантажується, чекаємо або повертаємо true (якщо логіка дозволяє)
    if (_isLoading) return true;

    _isLoading = true;
    try {
      _activeServiceTypes = await _serviceTypeApiService.getActiveServiceType();
      _isLoading = false;
      return true;
    } catch (e) {
      _isLoading = false;
      log("Помилка завантаження послуг: $e");
      return false; // Повертаємо false ТІЛЬКИ якщо дійсно сталась помилка
    }
  }

  Future<bool> loadEmployeeNamesByOrg(int? orgId) async {
    if (orgId == null) {
      log("Помилка: orgId дорівнює null");
      return false;
    }
    final existingList = employeeActiveNamesByOrgMap[orgId];
    if (existingList != null && existingList.isNotEmpty && !_isLoading) {
      log("Список імен організації вже існує, завантаження не потрібне");
      return true;
    }
    try {
      _isLoading = true;
      final List<EmployeeNameResponseDto> result = await _employeeApiService.getActiveEmployeeNamesByOrgId(orgId);
      employeeActiveNamesByOrgMap[orgId] = result;
      _isLoading = false;
      log("Дані для організації $orgId успішно записані в мапу.");
      return true;
    } catch (e) {
      log("Помилка при оновленні мапи: $e");
      return false;
    }
  }

  Future<bool> loadAllEmployeeByOrg(int? orgId) async {
    if (orgId == null) {
      log("Помилка: orgId дорівнює null");
      return false;
    }
    final existingList = allEmployeeNamesByOrgMap[orgId];
    if (existingList != null && existingList.isNotEmpty && !_isLoading) {
      log("Список імен організації вже існує, завантаження не потрібне");
      return true;
    }
    try {
      _isLoading = true;
      List<EmployeeEntity> result = [];
      if (orgId == 0) {
        result = await _employeeApiService.getEmployeeWithOutContract();
        allEmployeeNamesByOrgMap[0] = result;
      } else {
        result = await _employeeApiService.getAllEmployeeByOrgId(orgId);
        allEmployeeNamesByOrgMap[orgId] = result;
      }
      _isLoading = false;
      log("Дані для організації $orgId успішно записані в мапу.");
      return true;
    } catch (e) {
      log("Помилка при оновленні мапи: $e");
      return false;
    }
  }

  Future<void> loadMasterName(int? masterEmployee) async {
    if (masterEmployee != null && !_isLoading) {
      _isLoading = true;

      try {
        final masterDto = await _employeeApiService.getEmployeeName(masterEmployee);
        _isLoading = false;
        if (masterDto != null) {
          masterNameData = "${masterDto.lastName} ${masterDto.name} (ID: ${masterDto.id})";
        }
      } catch (e) {
        log("$e");
      }
    }
  }

  Future<bool> loadPiceList(List<int> organizationIdList) async {
    if (accessProvider.isDevProcess) {
      _priceList = MockData().prices;
      _allServiceTypes = MockData().allServiceTypes;
    }
    if (_priceList.isNotEmpty) {
      log("Price List exist in Provider");
      return true;
    } else {
      try {
        _priceList = await organizationService.getActualPrices(organizationIdList);
        return true;
      } catch (e) {
        log("$e");
        return false;
      }
    }
  }
}
