import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class LessonsService {
  final Dio _dio = ApiService().dio;

  LessonsService._internal();

  static final LessonsService _instance = LessonsService._internal();

  factory LessonsService() => _instance;

  Future<List<String>> loadLessonTypes(BuildContext context) async {
    var lessonTypesResponse = await _dio.get("/api/lesson/types");
    List<dynamic> data = lessonTypesResponse.data;
    return data.map((data) => (data.toString())).toList();
  }

  Future<List<String>> loadLessonStatuses(BuildContext context) async {
    var lessonStatuses = await _dio.get("/api/lesson/statuses");
    List<dynamic> data = lessonStatuses.data;
    return data.map((data) => (data.toString())).toList();
  }

  Future<List<String>> loadLessonCategory(BuildContext context) async {
    var lessonCategory = await _dio.get("/api/lesson/category");
    List<dynamic> data = lessonCategory.data;
    return data.map((data) => (data.toString())).toList();
  }

  Future<bool> updateLesson(LessonResponseDto lesson, BuildContext context) async {
    final DataProvider dataProvider = context.read<DataProvider>();
    try {
      dataProvider.isLoading = true;
      if (lesson.id == 0) {
        await _dio.post("/api/lesson/create", data: lesson.toMap());
      } else {
        await _dio.post("/api/lesson/update", data: lesson.toMap());
      }
      dataProvider.isLoading = false;
      return true;
    } catch (e) {
      log("Помилка додавання/оновлення уроку $e");
      dataProvider.isLoading = false;
      return false;
    }
  }

  Future<bool> updatePlanLesson(PlanningLessonResponseDto lesson, BuildContext context) async {
    final DataProvider dataProvider = context.read<DataProvider>();
    try {
      dataProvider.isLoading = true;
      if (lesson.id == 0) {
        await _dio.post("/api/planning_lesson/create", data: lesson.toMap());
      } else {
        await _dio.post("/api/planning_lesson/update", data: lesson.toMap());
      }
      dataProvider.isLoading = false;
      return true;
    } catch (e) {
      log("Помилка додавання/оновлення уроку $e");
      dataProvider.isLoading = false;
      return false;
    }
  }

  Future<bool> createLessonByPlanLesson(BuildContext context, int id, DateTime? date) async {
    final DataProvider dataProvider = context.read<DataProvider>();
    if (date == null) {
      return false;
    }
    try {
      dataProvider.isLoading = true;
      await _dio.post("/api/lesson/create_by_plan", data: {"planLessonId": id, "date": date.toIso8601String()});
      dataProvider.isLoading = false;
      return true;
    } catch (e) {
      log("Помилка уроку з плану $e");
      dataProvider.isLoading = false;
      return false;
    }
  }

  Future<bool> createLessonsByPlanDay(BuildContext context, DateTime? date, List<int> planIds, int? orgId) async {
    DataProvider dataProvider = context.read<DataProvider>();
    if (date == null || orgId == null) {
      return false;
    }
    try {
      planIds.toSet();
      dataProvider.isLoading = true;
      await _dio.post(
        "/api/lesson/create_all_by_plan",
        data: {"date": date.toIso8601String(), "organizationId": orgId, "planLessonIds": planIds},
      );
      dataProvider.isLoading = false;
      return true;
    } catch (e) {
      log("Помилка уроку з плану $e");
      dataProvider.isLoading = false;
      return false;
    }
  }

  Future<String?> getLessonPhone(BuildContext context, int? childId) async {
    if (childId == null) return null;
    final dataProvider = context.read<DataProvider>();
    try {
      dataProvider.isLoading = true;
      final response = await _dio.post(
        "/api/child/get_phone",
        queryParameters: {"childId": childId},
        options: Options(responseType: ResponseType.plain),
      );
      final phone = response.data?.toString().trim();
      if (phone == null || phone.isEmpty) return null;
      return phone;
    } catch (e) {
      log("Помилка отримання телефону для childId=$childId: $e");
      return null;
    } finally {
      dataProvider.isLoading = false;
    }
  }
}
