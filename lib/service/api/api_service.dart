import 'package:dio/dio.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import '../../configurations/vigvam_dialogs.dart';
import 'auth_interceptor.dart';

class ApiService {
  static final String host = "http://localhost:8080";

  //// - треба кожен раз перевіряти в параметрах WiFi ноута адресу
  // static final String host = "http://192.168.31.110:8080";


  ApiService._internal() {
    _initializeDio();
  }
  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: host,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ),
  );

  Dio get dio => _dio;

  void _initializeDio() {
    _dio.interceptors.add(AuthInterceptor(_dio));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) {
          if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout) {
            VigVamDialogs.showGlobalConnectError("Немає звʼязку з Базою Даних, перевірте підключення інтернету");
            return handler.next(e);
          }

          if (e.response?.data != null) {
            final data = e.response!.data;
            final String errorMessage = data is Map
                ? (data['message'] ?? data['error'] ?? "Помилка ${e.response?.statusCode}")
                : data.toString();

            print("❌ Backend Error: $data");

            final context = AppRouter.navigatorKey.currentContext;
            if (context != null) VigVamDialogs.showErrorDialog(context, errorMessage);
          }
          return handler.next(e);
        },
      ),
    );

    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
}

