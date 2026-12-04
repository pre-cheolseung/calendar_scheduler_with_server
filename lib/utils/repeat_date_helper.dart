import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

// 날짜 정규화, 정렬, 반복 계산
class RepeatDateHelper {
  // Cache 키와 100% 일치하도록 DateTime.utc(년, 월, 일)로 날짜 정규화
  static DateTime normalizeDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  // 시작 시간순(같으면 종료 시간순)으로 정렬
  static List<ScheduleModel> sortSchedules(List<ScheduleModel> schedules) {
    return schedules
      ..sort((a, b) {
        final startCompare = a.startTime.compareTo(b.startTime);
        if (startCompare != 0) return startCompare;
        return a.endTime.compareTo(b.endTime);
      });
  }

  // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
  static List<DateTime> generateRepeatDates({
    required DateTime startDate,
    required DateTime endDate,
    required RepeatType repeatType,
  }) {
    final List<DateTime> dates = [];
    final start = normalizeDate(startDate);
    final end = normalizeDate(endDate);

    DateTime current = start;
    int monthOffset = 0;

    while (!current.isAfter(end)) {
      if (repeatType == RepeatType.weekdays) {
        // 월요일(1) ~ 금요일(5)인 경우만 추가
        if (current.weekday >= DateTime.monday &&
            current.weekday <= DateTime.friday) {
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
        final targetYear = start.year + (start.month + monthOffset - 1) ~/ 12;
        final targetMonth = (start.month + monthOffset - 1) % 12 + 1;
        final lastDayOfTargetMonth =
            DateTime.utc(targetYear, targetMonth + 1, 0).day;
        final clampedDay =
            start.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : start.day;

        current = DateTime.utc(targetYear, targetMonth, clampedDay);
      }
    }

    return dates;
  }

  // 선택된 날짜가 속한 주(일요일 ~ 토요일)의 7일 날짜 리스트 반환
  static List<DateTime> getWeekDays(DateTime selectedDate) {
    final normalized = normalizeDate(selectedDate);
    // DateTime.sunday는 7이므로, % 7을 하면 일요일 = 0, 월요일 = 1 ... 토요일 = 6
    final daysFromSunday = normalized.weekday % 7;
    final sunday = DateTime.utc(
      normalized.year,
      normalized.month,
      normalized.day - daysFromSunday,
    );

    return List.generate(
      7,
      (index) => DateTime.utc(sunday.year, sunday.month, sunday.day + index),
    );
  }
}