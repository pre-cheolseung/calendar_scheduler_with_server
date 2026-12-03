import 'dart:async';
// import 'dart:io';

// import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:dio/dio.dart';

class ScheduleRepository {
  final _dio = Dio();
  //* Emulator *//
  // Android에서는 10.0.2.2가 localhost에 해당
  // final _targetUrl = 'http://${Platform.isAndroid ? '10.0.2.2' : 'localhost'}:3000/schedule';
  //* Android 실제 기기 + ADB Reverse *//
  // 백엔드 서버가 켜진 새 터미널에서 'adb reverse tcp:3000 tcp:3000' 입력하고 성공하면 '3000' 출력
  final _targetUrl = 'http://localhost:3000/schedule';
  //* iOS 실제 기기 *//
  // 터미널에서 'ipconfig getifaddr en0' 입력하고 IP 확인
  // final _targetUrl = 'http://[Mac IP Address]:3000/schedule';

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

  // // 일정을 생성하는 함수
  // Future<String> createSchedule({
  //   required ScheduleModel schedule,
  // }) async {
  //   final json = schedule.toJson();   // JSON으로 변환
  //   final resp = await _dio.post(_targetUrl, data: json);

  //   return resp.data?['id'];
  // }

  // 일정을 생성하는 함수
  Future<String> createSchedule({
    required ScheduleModel schedule,
  }) async {
    try {
      final json = schedule.toJson();
      final resp = await _dio.post(
        _targetUrl,
        data: json,
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );

      // debugPrint('Server actual response data: ${resp.data}');
      return resp.data['id'].toString(); // 숫자/문자 상관없이 String으로 안전 변환
    } catch (e) {
      // debugPrint('Server communication error occurred: $e');
      rethrow;
    }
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