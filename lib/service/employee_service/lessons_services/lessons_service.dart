import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/service/api/api_service.dart';

class LessonsService {
  final Dio _dio = ApiService().dio;

  Future<List<String>> loadLessonTypes() async {
    var lessonTypesResponse = await _dio.get("/api/lesson/types");
    List<dynamic> data = lessonTypesResponse.data;
    return data.map((data) => (data.toString())).toList();
  }

  Future<List<String>> loadLessonStatuses() async {
    var lessonStatuses = await _dio.get("/api/lesson/statuses");
    List<dynamic> data = lessonStatuses.data;
    return data.map((data) => (data.toString())).toList();
  }

  Future<List<String>> loadLessonCategory() async {
    var lessonCategory = await _dio.get("/api/lesson/category");
    List<dynamic> data = lessonCategory.data;
    return data.map((data) => (data.toString())).toList();
  }

  static Future<void> updateLesson(LessonResponseDto lesson) async {
    log("оновлюю урок id: ${lesson.id}");
  }


}