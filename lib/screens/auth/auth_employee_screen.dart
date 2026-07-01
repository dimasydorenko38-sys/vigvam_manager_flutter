import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/headlines_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/auth_service.dart';

import '../../components_of_screens/vigvam_design/bubble_background.dart';
import '../../configurations/app_router.dart';
import '../../configurations/vigvam_dialogs.dart';

class AuthEmployeeScreen extends StatefulWidget {
  const AuthEmployeeScreen({super.key});

  @override
  State<AuthEmployeeScreen> createState() => _AuthEmployeeScreenState();
}

class _AuthEmployeeScreenState extends State<AuthEmployeeScreen> {
  final  _loginController = TextEditingController();
  final  _passwordController = TextEditingController();
  final  _nameController = TextEditingController();
  final  _lastNameController = TextEditingController();
  final  _phoneController = TextEditingController();
  final  _birthdayController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _birthdayController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_birthdayController.text.isEmpty ) {
      VigVamDialogs.showErrorDialog(context, "Необхідно вказати дату народження");
      return;
    }

    final Map<String, dynamic> employeeData = {
      "login": _loginController.text.trim(),
      "password": _passwordController.text,
      "name": _nameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "phone": _phoneController.text,
      "birthday": VigVamRefactor.formatDateForBackend(_birthdayController.text),
    };

    try {
      await AuthService().createEmployee(employeeData);
      if (!mounted) return;
      VigVamDialogs.showCustomSnackBar(context, "Співробітника успішно створено!");
      await VigVamDialogs.delayScreen();
      if (!mounted) return;
      context.go(AppRouter.roleRouterScreenUrl);
    } catch (e) {
      print("Registration error caught in UI: $e");
    }
  }



  @override
  Widget build(BuildContext context) {
    // 🚀 ПІДКЛЮЧАЄМО ТЕМУ
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: kIsWeb ? VigVamAppBar(showInWeb: true) : VigVamAppBar(),
      body: Center(
        child: Stack(
          children: [
            VigVamBackgroundBubble(top: -300, right: 200, speedFactor: 4,),
            VigVamBackgroundBubble(),
            SingleChildScrollView(
              primary: true,
              child: Padding(
                padding: VigVamConstants.defaultPaddingScreen,
                child: AutofillGroup(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 170),
                        const VigVamHeadlines(text: "Форма реєстрації спеціалістів\nкомпанії ${VigVamConstants.businessName}"),
                        const SizedBox(height: 30),

                        // Поля введення використовують Primary колір теми для іконок
                        VigVamInputField(
                          controller: _loginController,
                          labelText: "Введіть логін",
                          prefixIcon: Icon(Icons.person, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 10),
                        VigVamInputField(
                          controller: _passwordController,
                          labelText: "Введіть пароль",
                          prefixIcon: Icon(Icons.vpn_key, color: theme.colorScheme.primary),
                          isPassword: true,
                        ),
                        const SizedBox(height: 10),
                        VigVamInputField(
                          controller: _nameController,
                          labelText: "Введіть імʼя",
                          prefixIcon: Icon(Icons.person_add, color: theme.colorScheme.primary),
                          autofill: const [AutofillHints.name],
                        ),
                        const SizedBox(height: 10),
                        VigVamInputField(
                          controller: _lastNameController,
                          labelText: "Введіть прізвище",
                          prefixIcon: Icon(Icons.person_add_alt, color: theme.colorScheme.primary),
                          autofill: const [AutofillHints.familyName],
                        ),
                        const SizedBox(height: 10),

                        // Телефон та Дата автоматично використовують Theme через context у методах VigVamInputField
                        VigVamInputField.getPhoneInput(context, _phoneController),
                        const SizedBox(height: 10),

                        SizedBox(
                          width: kIsWeb ? 400 : double.infinity,
                          child: VigVamInputField.getDatePickerField(
                            context,
                            _birthdayController,
                            "Вкажіть дату народження",
                          ),
                        ),
                        const SizedBox(height: 30),
                        ButtonAsLoginVigVam(
                            text: "Зареєструватися",
                            onPressed: _handleRegister
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
