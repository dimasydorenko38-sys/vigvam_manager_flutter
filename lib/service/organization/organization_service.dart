import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class OrganizationService {

  final Dio _dio = ApiService().dio;

  Future<OrganizationWithAllDetailsResponseDto?> getOrganizationWithDetailsById (int id) async {
    try {
      final response = await _dio.get("/api/organizations/all_details", queryParameters: {'id': id});
      if (response.data != null) {
        return OrganizationWithAllDetailsResponseDto.fromMap(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      log("Error in getOrganizationWithDetailsById: $e");
    }
    return null;
  }
}