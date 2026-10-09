import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/request/employee/update_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class EmployeeApiService {
  final Dio _dio = ApiService().dio;
  
  Future<EmployeeEntity?> getEmployeeEntity (BuildContext context, int empId, int? orgId) async {
    if(orgId == null){
      return null;
    }
    try{
      final response = await _dio.get("/api/employee/entity", queryParameters: {'employeeId': empId, 'organizationId': orgId});
      return EmployeeEntity.fromMap(response.data);
    }catch(e){
      log("Not found employee this ID: $empId ($e)");
    }
    return null;
  }


  Future<List<EmployeeNameResponseDto>> getActiveEmployeeNamesByOrgId(int orgId) async {
    try {
      final response = await _dio.get("/api/contract/active_names_by_org", queryParameters: {'organizationId': orgId});
      final List<dynamic> data = response.data;
      return data.map((data) => EmployeeNameResponseDto.fromMap(data as Map<String, dynamic>)).toList();

    } catch (e) {
      log("Error in getActiveEmployeeNamesByOrgId: $e");
      return [];
    }
  }

  Future<bool> updateEmployee(UpdateEmployeeResponseDto dto) async {
    try{
      await _dio.post("/api/employee/update", data: dto.toMap());
          return true;
    }catch(e){
      log("Помилка оновлення Працівника: ${dto.id} - ${dto.lastName}");
      return false;
    }
  }

  Future<EmployeeNameResponseDto?> getEmployeeName(int id) async {
    try{
      final response = await _dio.get("/api/employee/name", queryParameters: {'employeeId': id});
      return EmployeeNameResponseDto.fromMap(response.data);
    }catch(e){
      log("Error in getEmployeeName: $e");
      return null;
    }
  }

  Future<List<EmployeeEntity>> getAllEmployeeByOrgId(int orgId) async {
    try{
      final response = await _dio.get("/api/contract/all_active_by_org", queryParameters: {'organizationId': orgId});
      final List<dynamic> data = response.data;
      return data.map((data) => EmployeeEntity.fromMap(data as Map<String, dynamic>)).toList();
    }catch(e){
      log("Error in getAllEmployeeNamesByOrgId");
      return [];
    }
  }

  Future<List<EmployeeEntity>> getEmployeeWithOutContract() async {
    try{
      final response = await _dio.get("/api/employee/all_zero_contract");
      final List<dynamic> data = response.data;
      return data.map((data) => EmployeeEntity.fromMap(data as Map<String, dynamic>)).toList();
    }catch(e){
      log("Error in getAllEmployeeNamesByOrgId");
      return [];
    }
  }

  Future<bool> enableEmployee(int id) async {
    try{
      await _dio.post("/api/employee/enable", queryParameters: {"id": id});
      return true;
    }catch(e){
      log("$e");
      return false;
    }
  }

  Future<bool> disableEmployee(int id) async {
    try{
      await _dio.post("/api/employee/disable", queryParameters: {"id": id});
      return true;
    }catch(e){
      log("$e");
      return false;
    }
  }

  Future<Set<EmployeeEntity>> getAllEmployeeEntity() async {
    try{
      final response = await _dio.get("/api/employee/all");
      final List<dynamic> data = response.data;
      return data.map((data) => EmployeeEntity.fromMap(data as Map<String, dynamic>)).toSet();
    }catch(e){
      log("$e");
      return {};
    }
  }
} 