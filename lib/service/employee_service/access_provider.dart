import 'package:flutter/material.dart';
import 'package:vigvam_manager/dto/organization_response_dto.dart';

class NavigationModuleDto {
  final int id;
  final String title;
  final IconData? icon;

  NavigationModuleDto({required this.id, required this.title, this.icon});
}

class AccessProvider extends ChangeNotifier {
  Map<OrganizationResponseDto, Set<String>> _orgToRoles = {};

  Map<String, List<NavigationModuleDto>> _roleToNavbar = {};

  int? _selectedOrgId;
  String? _selectedRole;

  int? get selectedOrgId => _selectedOrgId;

  String? get selectedRole => _selectedRole;

  List<OrganizationResponseDto> get currentAuditorsOrgs => _orgToRoles.keys.toList();

  List<String> get currentAuditorsRoles {
    if (_selectedOrgId == null) return [];
    return _orgToRoles.entries.firstWhere((e) => e.key.id == _selectedOrgId).value.toList();
  }

  List<NavigationModuleDto> get currentNavbar => _roleToNavbar[_selectedRole] ?? [];

  void updateContext(int? orgId, String? role) {
    _selectedOrgId = orgId;
    _selectedRole = role;
    notifyListeners();
  }

  Future<void> createUserProvider() async {
    // Якщо мапа вже заповнена, не витрачаємо трафік
    // if (_orgToRoles.isNotEmpty) return;



    _orgToRoles = {
      OrganizationResponseDto(id: 1, organizationName: "VigVam Kyiv", organizationCity: "Kyiv"): {"ADMIN", "TEACHER"},
      OrganizationResponseDto(id: 2, organizationName: "Kyiv", organizationCity: "Kyiv"): {"SUPER_ADMIN", "TEACHER"},
    };

    _roleToNavbar = {
      "ADMIN": [
        NavigationModuleDto(id: 1, title: "Графік", icon: Icons.calendar_today),
        NavigationModuleDto(id: 2, title: "Фінанси", icon: Icons.monetization_on),
      ],
      "TEACHER": [NavigationModuleDto(id: 1, title: "Мій графік", icon: Icons.alarm)],
    };



    // Обов'язково повідомляємо систему про зміни
    notifyListeners();
    // ... логіка завантаження
  }
}
