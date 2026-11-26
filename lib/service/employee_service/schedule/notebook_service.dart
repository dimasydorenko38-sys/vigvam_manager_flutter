
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/dto/schedule/notebook_schedule_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class NotebookService {
  static final Dio _dio = ApiService().dio;
  final MockData _mockData = MockData();

  Future<List<NotebookPlanScheduleRequestDto>> findNotebooks(int? childId, int? orgId, BuildContext context) async {
    final DataProvider dataProvider = context.read<DataProvider>();
    if(dataProvider.isLoading){
    }
    if(childId ==null || orgId == null) [];
    if(context.read<AccessProvider>().isDevProcess) return _mockData.notebookPlanItems;
    try {
      final response = await _dio.post("/api/notebook_plan/find_active", data: {"childId": childId, "organizationId": orgId});
      final rawList = response.data as List<dynamic>? ?? [];
      return rawList
          .map((r) => NotebookPlanScheduleRequestDto.fromMap(r as Map<String, dynamic>))
          .toList();    } catch (e) {
      log("Error in disableOrganization: $e");
      return [];
    }
  }

  Future<bool> createNotebook(NotebookPlanScheduleRequestDto notebook) async {
    try {
      await _dio.post("/api/notebook_plan/create", data: notebook.toMap());
      return true;
    } catch (e) {
      log("Error in disableOrganization: $e");
    }
    return false;
  }

  Future<bool> disableNotebook(int? id) async {
    if(id == null || id==0) return false;
    try {
      await _dio.post("/api/notebook_plan/disable", data: id);
      return true;
    } catch (e) {
      log("Error in disableOrganization: $e");
    }
    return false;
  }

}
