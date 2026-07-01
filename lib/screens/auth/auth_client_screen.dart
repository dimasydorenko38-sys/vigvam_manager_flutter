import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/children_dynamic_list.dart';
import 'package:vigvam_manager/components_of_screens/headlines_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/service/auth_service.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';

import '../../components_of_screens/vigvam_design/bubble_background.dart';
import '../../dto/organization/organization_names_response_dto.dart';
import '../../dto/selectable_item_dto.dart';
import '../../dto/user/source_client_response_dto.dart';

class AuthClientScreen extends StatefulWidget {
  const AuthClientScreen({super.key});

  @override
  State<AuthClientScreen> createState() => _AuthClientScreenState();
}

class _AuthClientScreenState extends State<AuthClientScreen> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _photoPermission = true;
  final List<ChildControllers> _childControllers = [ChildControllers()];
  List<SelectableGenericItem<int>> _organizations = [];
  List<SelectableGenericItem<String>> _sources = [];
  String? _selectedSource;
  int? _selectedOrganizationId;

  bool _isLoading = true;
  final AuthService _authService = AuthService();
  final OrganizationService _organizationService = OrganizationService();

  @override
  void initState() {
    super.initState();
    _loadAllOrgName();
    _loadAllSourceClient();
  }

  Future<void> _loadAllOrgName() async {
    try {
      List<OrganizationNamesResponseDto> orgDto = await _organizationService.getAllOrganizationNames();
      final filteredOrgs = orgDto.where((orgDto)=>orgDto.organizationName != "Office").toList();
      setState(() {
        _organizations = filteredOrgs
            .map<SelectableGenericItem<int>>((dto) => SelectableGenericItem<int>.fromOrganizationResponseDto(dto))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        log("Помилка при завантаженні: $e");
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadAllSourceClient() async {
    try {
      List<SourceClientResponseDto> sourceDto = await _authService.getAllSourceClient();
      setState(() {
        _sources = sourceDto
            .map<SelectableGenericItem<String>>((dto) => SelectableGenericItem<String>.fromSourceClientResponseDto(dto))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print("Помилка при завантаженні: $e");
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    for (var child in _childControllers) {
      child.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_selectedSource == null || _selectedOrganizationId == null) {
      VigVamDialogs.showErrorDialog(
        context,
        "Обовʼязво оберіть філію та вкажіть звідки дізнались про ${VigVamConstants.businessName}",
      );
      return;
    }
    if (_childControllers.any((child) => child.birthday.text == "")) {
      VigVamDialogs.showErrorDialog(context, "Заповніть дату народження кожної дитини");
      return;
    }

    List<Map<String, dynamic>> childrenData = _childControllers.map((child) {
      return {
        "name": child.name.text.trim(),
        "lastName": child.lastName.text.trim(),
        "secondName": child.secondName.text.trim(),
        "birthdayDate": VigVamRefactor.formatDateForBackend(child.birthday.text), // YYYY-MM-DD
        "interests": child.interests.text.trim(),
        "requestForLessons": child.request.text.trim(),
        "diagnosis": null,
      };
    }).toList();

    final Map<String, dynamic> clientData = {
      "login": _loginController.text.trim(),
      "password": _passwordController.text,
      "phone": _phoneController.text.replaceAll(RegExp(r'[^\d]'), ''),
      "name": _nameController.text.trim(),
      "organizationId": _selectedOrganizationId,
      "photoPermission": _photoPermission,
      "sourceClient": _selectedSource,
      "children": childrenData,
    };

    try {
      await _authService.createClient(clientData);
      if (!mounted) return;
      VigVamDialogs.showCustomSnackBar(context, "Вітаю! Ви успішно зареєструвались");
      await VigVamDialogs.delayScreen();
      if (!mounted) return;
      context.go(AppRouter.roleRouterScreenUrl);
    } catch (e) {
      log("Registration error caught in UI: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🚀 ПІДКЛЮЧАЄМО ТЕМУ
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: kIsWeb ? VigVamAppBar(showInWeb: true) : VigVamAppBar(),
      body: Stack(
        children: [
          VigVamBackgroundBubble(speedFactor: 0.7,),
          VigVamBackgroundBubble(bottom: -1070, right: 200, speedFactor: 2,),
          SingleChildScrollView(
            primary: true,
            child: Center(
              child: Container(
                width: kIsWeb ? 450 : double.infinity,
                padding: VigVamConstants.defaultPaddingScreen,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 120),
                      const VigVamHeadlines(text: "Реєстрація клієнта\nVigVam.space"),
                      const SizedBox(height: 30),

                      // Поля тепер використовують тему через context всередині VigVamInputField
                      VigVamInputField(
                        controller: _loginController,
                        labelText: "Логін",
                        prefixIcon: Icon(Icons.account_circle, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(height: 10),
                      VigVamInputField(
                        controller: _passwordController,
                        labelText: "Пароль",
                        prefixIcon: Icon(Icons.vpn_key, color: theme.colorScheme.primary),
                        isPassword: true,
                      ),
                      const SizedBox(height: 10),
                      VigVamInputField(
                          controller: _nameController,
                          labelText: "Ваше ім'я",
                          prefixIcon: Icon(Icons.person, color: theme.colorScheme.primary)
                      ),
                      const SizedBox(height: 10),
                      VigVamInputField.getPhoneInput(context, _phoneController),
                      const SizedBox(height: 10),

                      VigVamInputField.getDropdownGeneric<int>(
                        context: context,
                        placeholder: "Оберіть філію",
                        icon: Icon(Icons.business_sharp, color: theme.colorScheme.primary),
                        startValue: _selectedOrganizationId,
                        items: _organizations,
                        onChanged: (val) => setState(() => _selectedOrganizationId = val),
                      ),
                      const SizedBox(height: 10),

                      VigVamInputField.getDropdownGeneric(
                        context: context,
                        placeholder: "Звідки про нас дізнались?",
                        icon: Icon(Icons.question_answer_outlined, color: theme.colorScheme.primary),
                        startValue: _selectedSource,
                        items: _sources,
                        onChanged: (val) => setState(() => _selectedSource = val),
                      ),

                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text("Дозвіл на фото/відео дитини в соц.мережі", style: theme.textTheme.bodyMedium),
                          ),
                          Switch(
                            value: _photoPermission,
                            onChanged: (bool value) => setState(() => _photoPermission = value),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      const Divider(),
                      const SizedBox(height: 30),
                      const VigVamHeadlines(text: "Зареєструвати дитину"),
                      const SizedBox(height: 15),
                      ChildrenDynamicList(controllers: _childControllers),
                      const SizedBox(height: 30),
                      ButtonAsLoginVigVam(text: "ЗАРЕЄСТРУВАТИСЯ", onPressed: _handleRegister),
                      const SizedBox(height: 200),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
