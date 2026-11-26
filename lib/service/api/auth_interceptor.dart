// import 'package:dio/dio.dart';
// import 'package:vigvam_manager/service/api/storage_service.dart';
//
// class AuthInterceptor extends Interceptor {
//   @override
//   void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
//     final String? token = await StorageService().getToken();
//
//     if (token != null && token.isNotEmpty) {
//       options.headers['Authorization'] = 'Bearer $token';
//     }
//     super.onRequest(options, handler);
//   }
// }

import 'package:dio/dio.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio);

  final Dio _dio;

  final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: ApiService.host,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final String? token = await StorageService().getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;

    // Не рефрешимо сам /api/login або /api/login/refresh, щоб не зациклитися
    if (status != 401 || path.contains('/api/login')) {
      return handler.next(err);
    }

    try {
      final refreshToken = await StorageService().getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await _logout();
        return handler.next(err);
      }

      final res = await _refreshDio.post(
        '/api/login/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = res.data;
      final String? newToken = data is Map ? data['token'] : null;

      if (newToken == null || newToken.isEmpty) {
        await _logout();
        return handler.next(err);
      }

      await StorageService().updateAccessToken(newToken);

      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newToken';
      final retryRes = await _dio.fetch(opts);
      return handler.resolve(retryRes);
    } catch (_) {
      await _logout();
      return handler.next(err);
    }
  }

  Future<void> _logout() async {
    await StorageService().clearAuth();
    final _ = AppRouter.navigatorKey.currentContext;
  }
}