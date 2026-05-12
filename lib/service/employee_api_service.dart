import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/user/create_access_provider_response_dto.dart';

import 'api/api_service.dart';

class EmployeeApiService {
  final Dio _dio = ApiService().dio;

  Future<CreateAccessProviderResponseRto> createDataForAccessProvider() async {
    try {
      final response = await _dio.get("/api/employee/access_provider");

      final Map<String, dynamic> responseData = response.data;

      // Повертаємо один об'єкт, а не список
      return CreateAccessProviderResponseRto.fromMap(responseData);
    } on DioException catch (e) {
      log("Помилка при отриманні доступу: ${e.message}");
      rethrow;
    }
  }
}