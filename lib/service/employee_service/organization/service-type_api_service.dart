
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class ServiceTypeApiService {
  final Dio _dio = ApiService().dio;



  
  Future<void> updateServiceType (Map<String, dynamic> requestData) async {
    await _dio.post('/api/service-type/update', data: requestData);
  }

  Future<void> createServiceType(Map<String, dynamic> data) async {
    await _dio.post('/api/service-type/add', data: data);
  }

  Future<bool> enabledServiceType (int id) async {
    try{
      await _dio.post("/api/service-type/enable", queryParameters: {"id": id});
      return true;
    }catch(e){
      log("$e");
      return false;
    }
  }

  Future<bool> disableServiceType (int id) async {
    try{
      await _dio.post("/api/service-type/disable", queryParameters: {"id": id});
      return true;
    }catch(e){
      log("$e");
      return false;
    }
  }

  Future<List<ServiceTypeResponseDto>> getAllServiceType () async{
    final response = await _dio.get('/api/service-type/all');
    final List<dynamic> data = response.data;
    return data.map((item) => ServiceTypeResponseDto.fromMap(item as Map<String, dynamic> )).toList();
  }

  Future<List<ServiceTypeResponseDto>> getActiveServiceType() async {
    final response = await _dio.get('/api/service-type/active');
    final List<dynamic> data = response.data;
    return data.map((item) => ServiceTypeResponseDto.fromMap(item as Map<String, dynamic> )).toList();
  }
}