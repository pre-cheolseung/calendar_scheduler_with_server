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
  final Set<String> _deletingIds = {};   // 현재 서버에서 삭제 진행 중인 일정 ID 목록

  ScheduleProvider({
    required this.repository,
  }) : super() {
    getSchedules(date: selectedDate);
  }

  // 날짜별 일정을 불러오는 함수
  // 서버에서 받아온 목록 중 '삭제 중인 ID'는 제외하고 캐시에 반영
  Future<void> getSchedules({
    required DateTime date,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = DateTime.utc(date.year, date.month, date.day);
    final resp = await repository.getSchedules(date: targetDate);   // API 요청

    // 삭제 진행 중인 일정이 서버 응답에 섞여 와도 화면에 다시 나타나지 않게 차단
    final filtered = resp.where((e) => !_deletingIds.contains(e.id)).toList();
    final sorted = _sortSchedules(filtered);   // 시작 시간순(같으면 종료 시간순)으로 정렬

    // 선택한 날짜의 일정들 업데이트
    cache.update(
      targetDate,
      (value) => sorted,
      ifAbsent: () => sorted,
    );

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 일정을 생성하는 함수
  Future<void> createSchedule({
    required ScheduleModel schedule,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = DateTime.utc(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
    );
    // debugPrint('Requested schedule creation to the server: ${schedule.toJson()}');

    final uuid = Uuid();
    final tempId = uuid.v4();   // 유일한 ID 값 생성
    final newSchedule = schedule.copyWith(
      id: tempId,   // 임시 ID 지정
      date: targetDate,   // 정규화된 날짜 적용
    );

    // 긍정적 응답 구간
    // 서버에서 응답을 받기 전에 캐시를 먼저 업데이트
    cache.update(
      targetDate,
      (value) => _sortSchedules([...value, newSchedule]),      // 시작 시간순(같으면 종료 시간순)으로 정렬
      ifAbsent: () => [newSchedule],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      final savedSchedule =
        await repository.createSchedule(schedule: schedule.copyWith(date: targetDate));   // API 요청
      // debugPrint('Server response complete! Issued ID: $savedSchedule');

      // 서버 응답 기반으로 캐시 업데이트
      cache.update(
        targetDate,
        (value) => value
          .map((e) => e.id == tempId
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

  // 반복 일정을 일괄 생성하는 함수 (일괄 캐시 반영 + 5개씩 병렬 전송)
  Future<void> createRepeatedSchedules({
    required ScheduleModel baseSchedule,
    required RepeatType repeatType,
    required DateTime endDate,
  }) async {
    // 반복 안 함이면 기존 단일 생성 함수만 실행
    if (repeatType == RepeatType.none) {
      await createSchedule(schedule: baseSchedule);

      return;
    }

    // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
    final dates = _generateRepeatDates(
      startDate: baseSchedule.date,
      endDate: endDate,
      repeatType: repeatType,
    );

    if (dates.isEmpty) return;

    final uuid = Uuid();
    // 각 날짜별 임시 일정 생성 (tempId 매핑)
    final List<({DateTime date, String tempId, ScheduleModel tempSchedule})> items =
        dates.map((date) {
      final normalizedDate = DateTime.utc(date.year, date.month, date.day);
      final tempId = uuid.v4();
      final tempSchedule = baseSchedule.copyWith(
        id: tempId,
        date: normalizedDate,
      );
      return (
        date: normalizedDate,
        tempId: tempId,
        tempSchedule: tempSchedule,
      );
    }).toList();

    // 긍정적 응답 구간
    // 모든 날짜의 캐시를 한 번에 업데이트 후 화면 1회 갱신
    for (final item in items) {
      cache.update(
        item.date,
        (value) => _sortSchedules([...value, item.tempSchedule]),      // 시작 시간순(같으면 종료 시간순)으로 정렬
        ifAbsent: () => [item.tempSchedule],
      );
    }

    notifyListeners();   // 캐시 업데이트 반영

    // 서버 부하를 막기 위해 5개씩 묶어서 병렬(Future.wait) 전송
    const chunkSize = 5;
    for (int i = 0; i < items.length; i += chunkSize) {
      final chunk = items.sublist(
        i,
        i + chunkSize > items.length ? items.length : i + chunkSize,
      );

      await Future.wait(
        chunk.map((item) async {
          try {
            final savedId = await repository.createSchedule(
              schedule: item.tempSchedule,
            );
            // 발급받은 진짜 ID로 교체
            cache.update(
              item.date,
              (value) => value
                  .map((e) => e.id == item.tempId ? e.copyWith(id: savedId) : e)
                  .toList(),
            );
          } catch (e) {
            // 실패한 항목만 롤백
            cache.update(
              item.date,
              (value) => value.where((e) => e.id != item.tempId).toList(),
            );
          }
        }),
      );
    }
  }

  // 기존 일정을 수정하는 함수
  Future<void> updateSchedule({
    required ScheduleModel oldSchedule,
    required ScheduleModel newSchedule,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = DateTime.utc(
      oldSchedule.date.year,
      oldSchedule.date.month,
      oldSchedule.date.day,
    );

    final uuid = Uuid();
    final tempId = uuid.v4();
    final tempSchedule = newSchedule.copyWith(id: tempId);

    // 긍정적 응답 구간
    // 캐시에서 기존 일정을 새 일정으로 즉시 교체 후 정렬
    cache.update(
      targetDate,
      // 시작 시간순(같으면 종료 시간순)으로 정렬
      (value) => _sortSchedules(
        value
          .map((e) => e.id == oldSchedule.id
            ? tempSchedule
            : e)
          .toList(),
      ),
      ifAbsent: () => [tempSchedule],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      // 서버에 새 일정 생성 후 기존 일정 삭제
      final savedId = 
        await repository.createSchedule(schedule: newSchedule.copyWith(date: targetDate));   // API 요청
        await repository.deleteSchedule(id: oldSchedule.id);   // API 요청

      // 서버에서 발급받은 진짜 ID로 캐시 갱신
      cache.update(
        targetDate,
        (value) => value
          .map((e) => e.id == tempId
              ? e.copyWith(
                id: savedId,
                )
              : e)
          .toList(),
      );
    } catch (e) {
      // 실패 시 원래 일정으로 롤백
      cache.update(
        targetDate,
        // 시작 시간순(같으면 종료 시간순)으로 정렬
        (value) => _sortSchedules(
          value
            .map((e) => e.id == tempId
                ? oldSchedule
                : e)
            .toList(),
        ),
      );
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }


  // 일정을 삭제하는 함수
  // 단일 삭제 시에도 _deletingIds 등록 후 완료되면 해제
  Future<void> deleteSchedule({
    required String id,
    required DateTime date,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = DateTime.utc(date.year, date.month, date.day);
    // 삭제할 일정 기억 (일치하는 항목이 없어도 에러 없이 null 반환)
    final targetSchedule = cache[targetDate]?.where((e) => e.id == id).firstOrNull;

    _deletingIds.add(id);   // 삭제 시작 표시

    // 긍정적 응답 구간
    // 응답 전에 캐시 먼저 업데이트
    cache.update(
      targetDate,
      (value) => value.where((e) => e.id != id).toList(),
      ifAbsent: () => [],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      await repository.deleteSchedule(id: id);   // API 요청
    } catch (e) {
      if (targetSchedule != null) {
        cache.update(
          targetDate,
          (value) => _sortSchedules([...value, targetSchedule]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
          ifAbsent: () => [targetSchedule],
        );
      }
    } finally {
      _deletingIds.remove(id);   // 서버 처리 완료 후 목록에서 해제
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 캐시에 시간과 내용이 동일한 다른 일정이 2개 이상 있는지 확인
  bool hasMatchingSchedules(ScheduleModel target) {
    int matchCount = 0;

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.content == target.content) {
          matchCount++;
          
          if (matchCount >= 2) return true;
        }
      }
    }

    return false;
  }

  // 캐시에 있는 동일한 시간·내용의 반복 일정을 모두 삭제
  Future<void> deleteMatchingSchedules(ScheduleModel target) async {
    final List<ScheduleModel> targetsToDelete = [];

    // 삭제할 모든 반복 일정 수집
    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.content == target.content) {
          targetsToDelete.add(item);
        }
      }
    }

    if (targetsToDelete.isEmpty) return;

    // 긍정적 응답 구간
    // 화면 에러 방지를 위해 모든 날짜의 캐시에서 한 번에 먼저 제거
    final targetIds = targetsToDelete.map((e) => e.id).toSet();
    _deletingIds.addAll(targetIds);   // 모든 반복 일정 ID를 삭제 중 목록에 등록

    // 캐시에서 한 번에 즉시 제거
    for (final dateKey in cache.keys) {
      cache[dateKey] = cache[dateKey]!
          .where((e) => !targetIds.contains(e.id))
          .toList();
    }

    notifyListeners();   // 방금 스와이프한 카드도 즉시 제거

    // 5개씩 묶어서 병렬로 서버 삭제 (실패한 항목만 원래 날짜로 복구)
    const chunkSize = 5;
    for (int i = 0; i < targetsToDelete.length; i += chunkSize) {
      final chunk = targetsToDelete.sublist(
        i,
        i + chunkSize > targetsToDelete.length ? targetsToDelete.length : i + chunkSize,
      );

      await Future.wait(
        chunk.map((item) async {
          try {
            await repository.deleteSchedule(id: item.id);
          } catch (e) {
            final normalizedDate = DateTime.utc(
              item.date.year,
              item.date.month,
              item.date.day,
            );
            cache.update(
              normalizedDate,
              (value) => _sortSchedules([...value, item]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
              ifAbsent: () => [item],
            );
          } finally {
            _deletingIds.remove(item.id);
          }
        }),
      );
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경하는 함수
  void changeSelectedDate({
    required DateTime date,
  }) {
    // Cache 키와 100% 일치하도록 DateTime.utc로 정규화
    selectedDate = DateTime.utc(date.year, date.month, date.day);   // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 캐시에 저장된 일정 중 키워드가 포함된 일정 검색
  List<ScheduleModel> searchSchedules(String query) {
    final trimmed = query.trim().toLowerCase();

    if (trimmed.isEmpty) return [];

    final List<ScheduleModel> results = [];

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.content.toLowerCase().contains(trimmed)) {
          results.add(item);
        }
      }
    }

    // 날짜순에서 시작 시간순으로 정렬
    results.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);

      if (dateCompare != 0) return dateCompare;

      return a.startTime.compareTo(b.startTime);
    });

    return results;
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