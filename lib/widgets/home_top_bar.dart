import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 홈 상단 Today 이동 버튼, 일정 검색 바
class HomeTopBar extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTodayPressed;
  final VoidCallback onSearchPressed;

  const HomeTopBar({
    super.key,

    required this.selectedDate,
    required this.onTodayPressed,
    required this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    // 상단 유틸리티 바 (Today 이동 버튼 + 일정 검색 버튼)
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            )
          else
            const SizedBox.shrink(),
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