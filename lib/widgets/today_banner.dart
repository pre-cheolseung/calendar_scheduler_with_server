import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/utils/date_formatter.dart';

// 선택 날짜와 해당되는 일정을 보여주는 위젯
class TodayBanner extends StatelessWidget {
  final DateTime selectedDate;   // 선택된 날짜
  final int count;   // 일정 개수

  const TodayBanner({
    super.key,

    required this.selectedDate,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    // 기본으로 사용할 글꼴
    final textStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    return Container(
      color: PRIMARY_COLOR,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormatter.formatDividerDate(selectedDate),   // 'November 30, 2026' 형태로 표시
              style: textStyle,
            ),
            Text(
              'Number of schedules : $count',   // 일정 개수 표시
              style: textStyle,
            ),
          ],
        ),
      ),
    );
  }
}