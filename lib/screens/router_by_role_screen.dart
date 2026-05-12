import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vigvam_manager/components_of_screens/headlines_vigvam.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:provider/provider.dart';

import '../configurations/constants.dart';
import '../service/api/storage_service.dart';
import '../service/employee_service/access_provider.dart';
import 'auth/login_screen.dart';

// class RouterByRoleScreen extends StatelessWidget {
//   const RouterByRoleScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<String?>(
//       future: StorageService.getToken(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(body: Center(child: CircularProgressIndicator()));
//         }
//
//         final token = snapshot.data;
//         if (token == null || token == "" || JwtDecoder.isExpired(token)) {
//           return const LoginScreen();
//         }
//
//         Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
//         String scope = decodedToken['scope'];
//
//         final String currentLocation = GoRouterState.of(context).matchedLocation;
//
//         WidgetsBinding.instance.addPostFrameCallback((_) async {
//           if (!context.mounted) return;
//
//           if (!scope.contains("CLIENT")) {
//             showDialog(
//               context: context,
//               barrierDismissible: false,
//               builder: (context) => const Center(
//                 child: CircularProgressIndicator(color: VigVamColors.primaryThemeColor),
//               ),
//             );
//
//             try {
//               await context.read<AccessProvider>().createUserProvider();
//             } catch (e) {
//               print("Помилка завантаження даних: $e");
//             } finally {
//               if (context.mounted && Navigator.of(context).canPop()) {
//                 Navigator.of(context).pop();
//               }
//             }
//             if (!context.mounted) return;
//             if (currentLocation != AppRouter.employeeHomeScreenFullUrl) {
//               context.go(AppRouter.employeeHomeScreenFullUrl);
//             }
//           } else {
//             if (currentLocation != AppRouter.clientHomeScreenFullUrl) {
//               context.go(AppRouter.clientHomeScreenFullUrl);
//             }
//           }
//         });
//         return const Scaffold(body: Center(child: CircularProgressIndicator()));
//       },
//     );
//   }
// }

class RouterByRoleScreen extends StatefulWidget {
  const RouterByRoleScreen({super.key});

  @override
  State<RouterByRoleScreen> createState() => _RouterByRoleScreenState();
}

class _RouterByRoleScreenState extends State<RouterByRoleScreen> {

  @override
  void initState() {
    super.initState();
    _checkAuthAndInit();
  }

  Future<void> _checkAuthAndInit() async {
    final token = await StorageService().getToken();

    if (!mounted) return;

    // 1. Перевірка токена
    if (token == null || token.isEmpty || JwtDecoder.isExpired(token)) {
      context.go(AppRouter.loginScreenUrl);
      return;
    }

    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      String scope = decodedToken['scope'] ?? "";

      if (!scope.contains("CLIENT")) {
        final accessProvider = context.read<AccessProvider>();
        accessProvider.clear();
        await accessProvider.createUserProvider();

        if (!mounted) return;
        context.go(AppRouter.employeeHomeScreenFullUrl);
      } else {
        context.go(AppRouter.clientHomeScreenFullUrl);
      }
    } catch (e) {
      debugPrint("Помилка ініціалізації: $e");
      if (mounted) context.go(AppRouter.loginScreenUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: VigVamColors.primaryThemeColor,
          ),
          SizedBox(height: 20,),
          VigVamHeadlines(text: "Не можу завнтажити Ваш токен для формування доступів, перевірте інтернет.")
        ],
      ),
    );
  }
}