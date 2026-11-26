import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? token = await StorageService().getToken();
  String initialRoute = token != null ? AppRouter.roleRouterScreenUrl : AppRouter.loginScreenUrl;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccessProvider()),
        ChangeNotifierProxyProvider<AccessProvider, DataProvider>(
          create: (context) => DataProvider(
            accessProvider: context.read<AccessProvider>(),
          ),
          update: (context, accessProvider, previousDataProvider) {
            return previousDataProvider ?? DataProvider(accessProvider: accessProvider);
          },
        ),
      ],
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

    // удалять, только для тестов
    // StorageService().clearAuth();

    _router = AppRouter.createRouter(AppRouter.employeeHomeScreenFullUrl, isDevMode: true);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AccessProvider>().createUserProvider(isDevTest: true, context);
    });

  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MaterialApp.router(
      routerConfig: _router,
      title: VigVamConstants.appName,
      supportedLocales: const [
        Locale('uk', 'UA'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('uk', 'UA'),

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Montserrat',

        switchTheme: SwitchThemeData(
          trackOutlineColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) return Colors.transparent; // Обводка зникає при увімкненні
            return Colors.grey.withOpacity(0.8); // Тонка ледь помітна обводка, коли вимкнений
          }),
          // 2. Змінюємо товщину обводки
          trackOutlineWidth: WidgetStateProperty.resolveWith<double>((states) {
            return 1.0; // Тут ви можете задати свою товщину (наприклад, 0, щоб прибрати взагалі)
          }),
        ),
        cardTheme: CardThemeData(
          margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
          elevation: 15,
          color: Colors.white.withOpacity(0.9)
          // color: VigVamColors.backgroundColor.withOpacity(0.75),
        ),
        // Налаштовуємо палітру Material 3 вручну
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: VigVamColors.primaryThemeColor,
          onPrimary: Colors.white,

          // Помаранчевий акцент ідеально підходить на роль Secondary
          secondary: VigVamColors.accentColorOrange,
          onSecondary: Colors.white,

          // Для карток та поверхонь (Surface) робимо чистий білий або ледь тонований
          surface: VigVamColors.backgroundColor,
          onSurface: Colors.black,
          inverseSurface: Colors.black54,
          onInverseSurface: Colors.white,

          // Кастомний колір для другорядних контейнерів (наприклад, твої блоки прайсів)
          surfaceVariant: Color.fromARGB(255, 108, 108, 108),
          onSurfaceVariant: VigVamColors.primaryTextColor,

          error: Colors.red,
          onError: Colors.white,
        ),

        // Глобальний бекграунд для всіх екранів
        scaffoldBackgroundColor: VigVamColors.backgroundColor,
        // Професійне налаштування текстової теми (забезпечує Montserrat всюди)
        textTheme: TextTheme(
          headlineMedium: const TextStyle(fontWeight: FontWeight.bold, color: VigVamColors.primaryTextColor),

          // 1. ВЕЛИКИЙ ЗАГОЛОВОК (Для екранів, Welcome-сторінок)
          displayMedium: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: VigVamColors.primaryTextColor),

          // 2. ПРОСТО ЗАГОЛОВОК (Для карток, розділів)
          titleLarge: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: VigVamColors.primaryTextColor, // style: TextStyle(
            height: 1.25,
          ),
          titleMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: VigVamColors.primaryTextColor),
          titleSmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: VigVamColors.primaryTextColor),

          // 3. БОДІ ТЕКСТ (Основний текст)
          bodyLarge: const TextStyle(fontSize: 16, color: Colors.black87, overflow: TextOverflow.clip),
          bodyMedium: const TextStyle(fontSize: 12, color: Colors.black87, overflow: TextOverflow.clip),

          // 4. СІРИЙ БОДІ ТЕКСТ (Уточнення, підзаголовки)
          bodySmall: const TextStyle(fontSize: 12, color: Colors.grey, overflow: TextOverflow.clip),

          // 5. ТЕКСТ НА КНОПКИ
          // labelLarge (Primary) - текст на фоні кнопки
          labelLarge: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            overflow: TextOverflow.ellipsis,
          ),
          // labelMedium (Secondary) - якщо треба контрастний текст (наприклад, на білій кнопці)
          labelMedium: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            overflow: TextOverflow.ellipsis,
          ),

          // 6. ДРІБНИЙ ТЕКСТ (Для підписів)
          labelSmall: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            color: Colors.grey.withOpacity(0.7),
            overflow: TextOverflow.ellipsis,
          ),

          // 7. ДРІБНИЙ НАПІВПРОЗОРИЙ СІРИЙ ТЕКСТ
          displaySmall: TextStyle(fontSize: 10, color: Colors.black54),
        ).apply(fontFamily: 'Montserrat'),

        // В вашому ThemeData
        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),

          // Колір мітки (Label) за замовчуванням
          labelStyle: const TextStyle(fontSize: 14, color: Colors.black54),

          // Колір мітки при фокусі (floatingLabel)
          floatingLabelStyle: const TextStyle(fontSize: 13, color: Colors.black54),

          // Фіксуємо рамку для всіх станів
          border: OutlineInputBorder(
            borderRadius: VigVamConstants.myBorderRadius,
            borderSide: const BorderSide(color: Colors.black38, width: 1.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: VigVamConstants.myBorderRadius,
            borderSide: const BorderSide(color: Colors.black38, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: VigVamConstants.myBorderRadius,
            borderSide: const BorderSide(color: Colors.black38, width: 1.0),
          ),
        ),

        dialogTheme: DialogThemeData(
          backgroundColor: theme.colorScheme.inverseSurface.withOpacity(0.9),
          shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
          // Заголовок беремо з Primary або OnSurface
          titleTextStyle: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onInverseSurface),
          // Контент робимо трохи блідішим, але в тон вашої теми
          contentTextStyle: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onInverseSurface),
          // barrierColor: theme.colorScheme.secondary,
        ),

        // Автоматичний дизайн для всіх Divider в додатку
        dividerTheme: DividerThemeData(color: VigVamColors.primaryThemeColor.withOpacity(0.15), thickness: 1),
      ),
    );
  }

}
