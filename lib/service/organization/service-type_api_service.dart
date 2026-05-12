
import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class ServiceTypeApiService {
  final Dio _dio = ApiService().dio;

  Future<List<ServiceTypeResponseDto>> getAllServiceType () async{
    final response = await _dio.get('/api/service-type/all');
    final List<dynamic> data = response.data;
    return data.map((item) => ServiceTypeResponseDto.fromMap(item as Map<String, dynamic> )).toList();
  }
  
  Future<void> updateServiceType (Map<String, dynamic> requestData) async {
    await _dio.post('/api/service-type/update', data: requestData);
  }

  Future<void> createServiceType(Map<String, dynamic> data) async {
    await _dio.post('/api/service-type/add', data: data);
  }
}