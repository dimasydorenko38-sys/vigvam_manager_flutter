import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/request/update_contract_without_salary_request_dto.dart';
import 'package:vigvam_manager/dto/request/update_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class ContractApiService {
  final Dio _dio = ApiService().dio;


  Future<List<ContractEmployeeResponseDto>> getActiveContractsByOrgId(int empId, int orgId, Status status) async {
    try {
      final response = await _dio.get("/api/contract/currents", queryParameters: {'employeeId': empId, 'organizationId': orgId, 'status': status.name});
      final List<dynamic> data = response.data;
      return data.map((data) => ContractEmployeeResponseDto.fromMap(data as Map<String, dynamic>)).toList();

    } catch (e) {
      log("Error in getActiveContractsByOrgId: $e");
      return [];
    }
  }

  Future<bool> updateContractWithOutSalary(UpdateContractWithOutSalaryRequestDto dto) async {
    try {
      await _dio.post("/api/contract/update/status&master", data: dto.toMap());
      return true;
    } catch (e) {
      log("Error in updateContractWithOutSalary: $e");
      return false;
    }
  }


}