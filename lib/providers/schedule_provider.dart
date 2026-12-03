import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';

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

  // 일정을 생성하는 함수
  void createSchedule({
    required ScheduleModel schedule,
  }) async {
    final targetDate = schedule.date;
    debugPrint('Requested schedule creation to the server: ${schedule.toJson()}');
    final savedSchedule = await repository.createSchedule(schedule: schedule);   // POST 메서드 송신
    debugPrint('Server response complete! Issued ID: $savedSchedule');

    cache.update(
      targetDate,
      // 현존하는 캐시 리스트 끝에 새로운 일정 추가
      (value) => [
        ...value,
        schedule.copyWith(
          id: savedSchedule,
        ),
      ]..sort(
        (a, b) => a.startTime.compareTo(
          b.startTime,
        ),
      ),
      ifAbsent: () => [
        schedule.copyWith(
          id: savedSchedule,
        ),
      ],   // 날짜에 해당되는 값이 없다면 새로운 리스트에 새로운 일정 하나만 추가
    );

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
    debugPrint('Screen refresh (notifyListeners) complete!');
  }

  // 일정을 삭제하는 함수
  void deleteSchedule({
    required String id,
    required DateTime date,
  }) async {
    await repository.deleteSchedule(id: id);   // DELETE 메서드 송신

    // 캐시에서 데이터 삭제
    cache.update(
      date,
      (value) => value.where((e) => e.id != id).toList(),
      ifAbsent: () => [],
    );

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경하는 함수
  void changeSelectedDate({
    required DateTime date,
  }) {
    selectedDate = date;   // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }
}