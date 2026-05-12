
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

import '../dto/organization/organization_names_response_dto.dart';
import '../dto/user/source_client_response_dto.dart';


class AuthService {
  final Dio _dio = ApiService().dio;
  final storage = StorageService();

  Future<void> createEmployee(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/employee/add', data: data);
    await StorageService().trySaveTokensFromMap(response.data);
  }

  Future<void> createClient(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/clients/add', data: data);
    await StorageService().trySaveTokensFromMap(response.data);
  }

  Future<void> login(Map<String, dynamic> data) async {
    final response = await _dio.get('/api/login', data: data);
    await StorageService().trySaveTokensFromMap(response.data);
  }

  Future<List<OrganizationNamesResponseDto>> getAllOrganizationNames() async {
    try {
      final response = await _dio.get("/api/organizations/all_active_names");
      final List<dynamic> data = response.data;
      return data.map((item) => OrganizationNamesResponseDto.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log("Помилка в getAllOrganizationNames через Stream: $e");
      return [];
    }
  }

  Future<List<SourceClientResponseDto>> getAllSourceClient() async {
    final response = await _dio.get("/api/login/all_source_client");
    return (response.data as List).map((json) => SourceClientResponseDto.fromJson(json)).toList();
  }
}
