import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class OrganizationService {
  final Dio _dio = ApiService().dio;

  Future<OrganizationWithAllDetailsResponseDto?> getOrganizationWithDetailsById(int id) async {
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

  Future<bool> enableOrganization(int id) async {
    try {
      await _dio.post("/api/organizations/enable", data: {'id': id});
      return true;
    } catch (e) {
      log("Error in enableOrganization: $e");
    }
    return false;
  }

  Future<bool> disableOrganization(int id) async {
    try {
      await _dio.post("/api/organizations/disable", data: {'id': id});
      return true;
    } catch (e) {
      log("Error in disableOrganization: $e");
    }
    return false;
  }

  Future<List<OrganizationNamesResponseDto>> getAllOrganizationNames() async {
    try {
      final response = await _dio.get("/api/organizations/all_active_names");
      final List<dynamic> data = response.data;
      return data.map((item) => OrganizationNamesResponseDto.fromMap(item as Map<String, dynamic>)).toList();
    } catch (e) {
      log("Помилка в getAllOrganizationNames через Stream: $e");
      return [];
    }
  }

  Future<List<OrganizationNamesResponseDto>> getAllOrgForSuperAdmin() async {
    try {
      final response = await _dio.get("/api/organizations/all_names");
      List<dynamic> data = response.data;
      return data.map((item) => OrganizationNamesResponseDto.fromMap(item)).toList();
    } catch (e) {
      log("ERROR: getAllOrgForSuperAdmin: $e");
    }
    return [];
  }


  Future<List<PriceOrganizationResponseDto>> getActualPrices(List<int> organizationIdList) async {
    try {
      final response = await _dio.get("/api/organizations/active_prices", queryParameters: {'orgIds': organizationIdList.join(',')});
      final List<dynamic> data = response.data;
      return data.map((item) => PriceOrganizationResponseDto.fromMap(item as Map<String, dynamic>)).toList();
    } catch (e) {
      log("Помилка getActualPrices: $e");
      return [];
    }
  }

  Future<bool> updatePrice(int id, PriceOrganizationResponseDto currentPrice) async {
    try {
      await _dio.post("/api/organizations/price/update/$id", data: currentPrice.toMap());
      return true;
    } on DioException catch (e) {
      log("Dio Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("General Error: $e");
      rethrow;
    }
  }

  Future<bool> deletePrice(int id) async {
    try {
      await _dio.post("/api/organizations/price/invalidate/$id");
      return true;
    } on DioException catch (e) {
      log("Dio Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("General Error: $e");
      rethrow;
    }
  }

  Future<bool> updateOrganization(int id, OrganizationWithAllDetailsResponseDto currentOrg) async {
    try {
      await _dio.post("/api/organizations/update", data: currentOrg.toMap());
      return true;
    } on DioException catch (e) {
      log("Dio Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("General Error: $e");
      rethrow;
    }
  }

  Future<bool> createOrganization(OrganizationWithAllDetailsResponseDto currentOrg) async {
    try {
      await _dio.post("/api/organizations/add", data: currentOrg.toMap());
      return true;
    } on DioException catch (e) {
      log("Dio Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("General Error: $e");
      rethrow;
    }
  }
}
