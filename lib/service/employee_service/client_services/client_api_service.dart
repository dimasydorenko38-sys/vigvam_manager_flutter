import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class ClientApiService {
  final Dio _dio = ApiService().dio;


  Future<bool> enableClient(int id) async {
    try {
      final response = await _dio.post("/api/clients/enable", queryParameters: {"clientId": id});
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      }
      return false;
    } catch (e) {
      log("Помилка при увімкненні дитини: $e");
      return false;
    }
  }

  Future<bool> disableClient(int id) async {
    try {
      final response = await _dio.post("/api/clients/disable", queryParameters: {"clientId": id});
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      }
      return false;
    } catch (e) {
      log("Помилка при вимкнення дитини: $e");
      return false;
    }
  }


  Future<ClientEntity?> getById(int id) async {
    try {
      final response = await _dio.get("/api/clients/by_id", queryParameters: {'clientId': id});
      return ClientEntity.fromMap(response.data);
    } catch (e, stackTrace) {
      log("Помилка завантаження Профілю дитни за ID: $id $stackTrace}");
      return null;
    }
  }

  Future<List<ClientEntity>> getActiveByOrg(int organizationId) async {
    try{
      final response = await _dio.get("/api/clients/active/org", queryParameters: {'organizationId': organizationId});
      final data = response.data as List<dynamic>;
      return data.map((el) => ClientEntity.fromMap(el)).toList();
    }catch (e) {
      log("Помилка завантаження активних клієнів по організації ID: $organizationId => ($e)");
      return [];
    }
  }

  Future<List<ClientEntity>> getAllClients() async {
    try{
      final response = await _dio.get("/api/clients/all");
      final data = response.data as List<dynamic>;
      return data.map((el) => ClientEntity.fromMap(el)).toList();
    }catch(e){
      log("Помилка завантаження клієнтів мережі: $e");
      rethrow;
    }
  }
}
