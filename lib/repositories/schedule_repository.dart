import 'dart:async';
import 'dart:io';

import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:dio/dio.dart';

class ScheduleRepository {
  final _dio = Dio();
  // 안드로이드에서는 10.0.2.2가 localhost에 해당
  final _targetUrl = 'http://${Platform.isAndroid ? '10.0.2.2' : 'localhost'}:3000/schedule';

  // 일정을 가져오는 함수
  Future<List<ScheduleModel>> getSchedules({
    required DateTime date,
  }) async {
    final resp = await _dio.get(
      _targetUrl,
      // Query 매개변수
      queryParameters: {
        'date': '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}',
      },
    );

    // 모델 인스턴스로 데이터 매핑
    return resp.data.map<ScheduleModel>(
      (x) => ScheduleModel.fromJson(
        json: x,
      ),
    ).toList();
  }

  // 일정을 생성하는 함수
  Future<String> createSchedule({
    required ScheduleModel schedule,
  }) async {
    final json = schedule.toJson();   // JSON으로 변환
    final resp = await _dio.post(_targetUrl, data: json);

    return resp.data?['id'];
  }

  // 일정을 삭제하는 함수
  Future<String> deleteSchedule({
    required String id,
  }) async {
    final resp = await _dio.delete(_targetUrl, data: {
      'id': id,   // 삭제할 ID 값
    });

    return resp.data?['id'];   // 삭제된 ID 값 반환
  }
}