import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';

import 'package:provider/provider.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository repository;   // API 요청 로직을 담은 클래스

  // 선택한 날짜
  DateTime selectedDate = DateTime.utc(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  Map<DateTime, List<ScheduleModel>> cache = {};   // 일정 정보를 저장해 둘 변수

  ScheduleProvider({
    required this.repository,
  }) : super() {
    getSchedules(date: selectedDate);
  }

  // 날짜별 일정을 불러오는 함수
  void getSchedules({
    required DateTime date,
  }) async {
    final resp = await repository.getSchedules(date: date);   // GET 메서드 송신

    cache.update(date, (value) => resp, ifAbsent: () => resp);   // 선택한 날짜의 일정들 업데이트

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }
}