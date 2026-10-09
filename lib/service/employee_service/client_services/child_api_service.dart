import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class ChildApiService {
  final Dio _dio = ApiService().dio;

  Future<List<ChildEntity>> getActiveChildrenByOrg(int orgId) async {
    try {
      final response = await _dio.get("/api/child/active/by_org", queryParameters: {'organizationId': orgId});
      List<dynamic> data = response.data;
      return data.map((d) => ChildEntity.fromMap(d)).toList();
    } catch (e) {
      log("Not found children by organization this ID: $orgId ($e)");
    }
    return [];
  }

  Future<bool> enableChild(int id) async {
    try {
      final response = await _dio.post("/api/child/enable", queryParameters: {"childId": id});
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      }
      return false;
    } catch (e) {
      log("Помилка при увімкненні дитини: $e");
      return false;
    }
  }

  Future<bool> disableChild(int id) async {
    try {
      final response = await _dio.post("/api/child/disable", queryParameters: {"childId": id});
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      }
      return false;
    } catch (e) {
      log("Помилка при вимкнення дитини: $e");
      return false;
    }
  }

  Future<bool> update(ChildEntity childEntity) async {
    try {
      final response = await _dio.post("/api/child/update", data: childEntity.toMap());
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      }
      return false;
    } catch (e) {
      log("Помилка оновлення профілю дитини $e");
      return false;
    }
  }

  Future<ChildEntity?> getById(int id) async {
    try {
      final response = await _dio.get("/api/child/by_id", queryParameters: {'childId': id});
      return ChildEntity.fromMap(response.data);
    } catch (e, stackTrace) {
      log("Помилка завантаження Профілю дитни за ID: $id $stackTrace}");
      return null;
    }
  }
}
