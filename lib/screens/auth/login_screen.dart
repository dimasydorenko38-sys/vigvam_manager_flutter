import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';
import 'package:vigvam_manager/service/auth_service.dart';

import '../../configurations/vigvam_dialogs.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegistration () async {
    Map<String, dynamic> data = {
      "login":_loginController.text.trim(),
      "password":_passwordController.text,
    };
    try{
      await AuthService().login(data);
      if(!mounted) return;
      VigVamDialogs.showCustomSnackBar(context, "Радий знову Ваc бачити");
      await VigVamDialogs.delayScreen();
      if(!mounted) return;
      context.go(AppRouter.roleRouterScreenUrl);
    }catch(e){
      log("Login error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: kIsWeb ? const VigVamAppBar(showInWeb: true) : const VigVamAppBar(),
      body: Stack(
        children: [
          const VigVamBackgroundBubble(),
          SingleChildScrollView(
            primary: true,
            child: Center(
              child: Padding(
                padding: VigVamConstants.defaultPaddingScreen,
                child: Column(
                  children: [
                    const SizedBox(height: 140),
                    Image.asset(VigVamConstants.logoVigVam, width: 300),
                    const SizedBox(height: 20),

                    // Поля введення з адаптивними іконками
                    VigVamInputField(
                      controller: _loginController,
                      labelText: 'Введіть логін',
                      prefixIcon: Icon(Icons.person, color: theme.colorScheme.primary),
                      autofill: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 10),
                    VigVamInputField(
                      controller: _passwordController,
                      labelText: "Введіть пароль",
                      prefixIcon: Icon(Icons.vpn_key, color: theme.colorScheme.primary),
                      isPassword: true,
                      autofill: const [AutofillHints.password],
                    ),
                    const SizedBox(height: 25),

                    ButtonAsLoginVigVam(
                        text: "УВІЙТИ",
                        onPressed: _handleRegistration
                    ),
                    const SizedBox(height: 10),
                    ButtonAsLoginVigVam.white(
                      text: "Зареєструватися",
                      onPressed: () {
                        context.push(AppRouter.authClientFullUrl);
                        log("Натиснуто Зареєструватися");
                      },
                    ),

                    const SizedBox(height: 200),

                    // Стилізація тексту реєстрації спеціаліста через тему
                    TextButton(
                      onPressed: () {
                        context.push(AppRouter.authEmployeeFullUrl);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 16),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                          "Зареєструватися як Спеціаліст",
                          style: TextStyle(fontSize: 11, color: theme.colorScheme.surfaceVariant.withOpacity(0.1)),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _clearSession();
  }

  void _clearSession() async {
    await StorageService().clearAuth();
  }
}
