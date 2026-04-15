
import 'package:dio/dio.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

import '../dto/organization_response_dto.dart';
import '../dto/source_client_response_dto.dart';


class AuthService {
  final Dio _dio = ApiService().dio;
  final storage = StorageService();

  Future<void> createEmployee(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/employee/add', data: data);
    storage.extractAndSaveTokens(response);
  }

  Future<void> createClient(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/clients/add', data: data);
    storage.extractAndSaveTokens(response);
  }

  Future<void> login(Map<String, dynamic> data) async {
    final response = await _dio.get('/api/login', data: data);
    storage.extractAndSaveTokens(response);
  }

  Future<List<OrganizationResponseDto>> getAllOrganizationNames() async {
    final response = await _dio.get("/api/organizations/crud/all_active_names");
    return (response.data as List).map((json) => OrganizationResponseDto.fromJson(json)).toList();
  }

  Future<List<SourceClientResponseDto>> getAllSourceClient() async {
    final response = await _dio.get("/api/login/all_source_client");
    return (response.data as List).map((json) => SourceClientResponseDto.fromJson(json)).toList();
  }
}
