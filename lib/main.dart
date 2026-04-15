import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? token = await StorageService.getToken();

  String initialRoute = token != null ? AppRouter.roleRouterScreenUrl : AppRouter.loginScreenUrl;

  runApp(
    ChangeNotifierProvider(
      create: (context) => AccessProvider(),
      child: VigVamManager(initialRoute: initialRoute),
    ),
  );
}

class VigVamManager extends StatefulWidget {
  final String initialRoute;
  const VigVamManager({super.key, required this.initialRoute});

  @override
  State<VigVamManager> createState() => _VigVamManagerState();
}


class _VigVamManagerState extends State<VigVamManager> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // _router = AppRouter.createRouter(widget.initialRoute);

    //удалять, только для тестов
    _router = AppRouter.createRouter(AppRouter.employeeHomeScreenFullUrl, isDevMode: true);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AccessProvider>().createUserProvider();
    });

  }

    @override
    Widget build(BuildContext context) {
      return MaterialApp.router(
        routerConfig: _router,
        title: VigVamConstants.appName,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Montserrat',
          textTheme: const TextTheme().apply(
            fontFamily: 'Montserrat',
          ),
          colorScheme: ColorScheme.fromSeed(seedColor: VigVamColors.primaryThemeColor),
          scaffoldBackgroundColor: VigVamColors.backgroundColor,
        ),
      );
    }
  }

