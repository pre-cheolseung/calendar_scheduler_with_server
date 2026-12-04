import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

import 'package:table_calendar/table_calendar.dart';

// 홈 상단 Today 이동 버튼, 일정 검색 바
class HomeTopBar extends StatelessWidget {
  final DateTime selectedDate;
  final CalendarFormat calendarFormat;   // 현재 달력 보기 모드 (월간 및 주간)
  final VoidCallback onTodayPressed;
  final VoidCallback onFormatToggled;   // 모드 전환 버튼 콜백
  final VoidCallback onSearchPressed;

  const HomeTopBar({
    super.key,

    required this.selectedDate,
    required this.calendarFormat,
    required this.onTodayPressed,
    required this.onFormatToggled,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isWeekMode = calendarFormat == CalendarFormat.week;

    // 상단 유틸리티 바 (Today 이동 버튼 + 일정 검색 버튼)
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      child: Row(
        children: [
          // 선택된 날짜가 오늘이 아닐 때만 'Today' 버튼 표시
          if (!_isToday(selectedDate))
            InkWell(
              onTap: onTodayPressed,
              borderRadius: BorderRadius.circular(20.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: PRIMARY_COLOR.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.today,
                      color: PRIMARY_COLOR,
                      size: 15.0,
                    ),
                    SizedBox(width: 4.0),
                    Text(
                      'Today',
                      style: TextStyle(
                        color: PRIMARY_COLOR,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Spacer(),   // 오른쪽 버튼들을 우측으로 밀어줌
          // 월간 및 주간 전환 버튼
          InkWell(
            onTap: onFormatToggled,
            borderRadius: BorderRadius.circular(20.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6F8),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    isWeekMode ? Icons.calendar_view_month : Icons.calendar_view_week,
                    size: 15.0,
                    color: PRIMARY_COLOR,
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    isWeekMode ? 'Month' : 'Week',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4.0),
          // 우측 일정 검색 버튼
          IconButton(
            onPressed: onSearchPressed,
            icon: const Icon(
              Icons.search,
              color: Colors.black87
            ),
            tooltip: 'Search schedules',
          ),
        ],
      ),
    );
  }

  // 선택된 날짜가 오늘인지 확인하는 함수
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}