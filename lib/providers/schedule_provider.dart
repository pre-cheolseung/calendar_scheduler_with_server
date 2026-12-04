import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';

import 'package:uuid/uuid.dart';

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
    final resp = await repository.getSchedules(date: date);   // API 요청
    final sorted = _sortSchedules(resp);   // 시작 시간순(같으면 종료 시간순)으로 정렬

    // 선택한 날짜의 일정들 업데이트
    cache.update(
      date,
      (value) => sorted,
      ifAbsent: () => sorted,
    );

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 일정을 생성하는 함수
  void createSchedule({
    required ScheduleModel schedule,
  }) async {
    final targetDate = schedule.date;
    // debugPrint('Requested schedule creation to the server: ${schedule.toJson()}');

    final uuid = Uuid();
    final tempId = uuid.v4();   // 유일한 ID 값 생성
    final newSchedule = schedule.copyWith(
      id: tempId,   // 임시 ID 지정
    );

    // 긍정적 응답 구간
    // 서버에서 응답을 받기 전에 캐시를 먼저 업데이트
    cache.update(
      targetDate,
      (value) => _sortSchedules([...value, newSchedule]),
      ifAbsent: () => [newSchedule],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      final savedSchedule = await repository.createSchedule(schedule: schedule);   // API 요청
      // debugPrint('Server response complete! Issued ID: $savedSchedule');

      // 서버 응답 기반으로 캐시 업데이트
      cache.update(
        targetDate,
        (value) => value.map((e) => e.id == tempId
            ? e.copyWith(
              id: savedSchedule,
              )
            : e)
        .toList(),
      );
    } catch (e) {
      // 생성 실패 시 캐시 롤백
      cache.update(
        targetDate,
        (value) => value.where((e) => e.id != tempId).toList(),
      );
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
    // debugPrint('Screen refresh (notifyListeners) complete!');
  }

  // 반복 일정을 일괄 생성하는 함수
  void createRepeatedSchedules({
    required ScheduleModel baseSchedule,
    required RepeatType repeatType,
    required DateTime endDate,
  }) {
    // 반복 안 함이면 기존 단일 생성 함수만 실행
    if (repeatType == RepeatType.none) {
      createSchedule(schedule: baseSchedule);

      return;
    }

    // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
    final dates = _generateRepeatDates(
      startDate: baseSchedule.date,
      endDate: endDate,
      repeatType: repeatType,
    );

    // 계산된 날짜들마다 각각 일정 생성 실행
    for (final date in dates) {
      createSchedule(
        schedule: baseSchedule.copyWith(date: date),
      );
    }
  }

  // 일정을 삭제하는 함수
  void deleteSchedule({
    required String id,
    required DateTime date,
  }) async {
    // 삭제할 일정 기억
    final targetSchedule = cache[date]!.firstWhere(
      (e) => e.id == id,
    );

    // 긍정적 응답 (응답 전에 캐시 먼저 업데이트)
    cache.update(
      date,
      (value) => value.where((e) => e.id != id).toList(),
      ifAbsent: () => [],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      await repository.deleteSchedule(id: id);   // API 요청
    } catch (e) {
      cache.update(
        date,
        (value) => _sortSchedules([...value, targetSchedule]),
      );
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경하는 함수
  void changeSelectedDate({
    required DateTime date,
  }) {
    selectedDate = date;   // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 시작 시간순(같으면 종료 시간순)으로 정렬하는 공통 함수
  List<ScheduleModel> _sortSchedules(List<ScheduleModel> schedules) {
    return schedules
      ..sort((a, b) {
        final startCompare = a.startTime.compareTo(b.startTime);

        if (startCompare != 0) return startCompare;

        return a.endTime.compareTo(b.endTime);
      });
  }

  // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
  List<DateTime> _generateRepeatDates({
    required DateTime startDate,
    required DateTime endDate,
    required RepeatType repeatType,
  }) {
    final List<DateTime> dates = [];
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final end = DateTime.utc(endDate.year, endDate.month, endDate.day);

    DateTime current = start;
    int monthOffset = 0;

    while (!current.isAfter(end)) {
      if (repeatType == RepeatType.weekdays) {
        // 월요일(1) ~ 금요일(5)인 경우만 추가
        if (current.weekday >= DateTime.monday && current.weekday <= DateTime.friday) {
          dates.add(current);
        }
        current = DateTime.utc(current.year, current.month, current.day + 1);
      } else if (repeatType == RepeatType.daily) {
        dates.add(current);
        current = DateTime.utc(current.year, current.month, current.day + 1);
      } else if (repeatType == RepeatType.weekly) {
        dates.add(current);
        current = DateTime.utc(current.year, current.month, current.day + 7);
      } else if (repeatType == RepeatType.monthly) {
        dates.add(current);
        monthOffset++;
        // 매월 반복 시 31일 -> 2월 28일처럼 말일 초과 보정
        final targetYear = start.year + (start.month + monthOffset - 1) ~/ 12;
        final targetMonth = (start.month + monthOffset - 1) % 12 + 1;
        final lastDayOfTargetMonth = DateTime.utc(targetYear, targetMonth + 1, 0).day;
        final clampedDay = start.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : start.day;

        current = DateTime.utc(targetYear, targetMonth, clampedDay);
      }
    }

    return dates;
  }
}