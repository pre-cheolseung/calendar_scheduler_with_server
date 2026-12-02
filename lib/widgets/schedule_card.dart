import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 일정 위젯
class ScheduleCard extends StatelessWidget {
  final int startTime;
  final int endTime;
  final String content;

  const ScheduleCard({
    Key? key,

    required this.startTime,
    required this.endTime,
    required this.content,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: PRIMARY_COLOR,
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        // 높이를 내부 위젯들의 최대 높이로 설정
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 시작과 종료 시간을 보여주는 위젯
              _Time(
                startTime: startTime,
                endTime: endTime
              ),
              const SizedBox(width: 16.0),
              // 일정 내용을 보여주는 위젯
              _Content(
                content: content,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 시작과 종료 시간을 보여주는 위젯
class _Time extends StatelessWidget {
  final int startTime;   // 시작 시간
  final int endTime;   // 종료 시간

  const _Time({
    Key? key,

    required this.startTime,
    required this.endTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: PRIMARY_COLOR,
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
    );

    // 시간을 위에서 아래로 배치
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${startTime.toString().padLeft(2, '0')}:00',   // 숫자가 두 자릿수가 안 되면 0을 삽입
          style: textStyle,
        ),
        Text(
          '${endTime.toString().padLeft(2, '0')}:00',   // 숫자가 두 자릿수가 안 되면 0을 삽입
          style: textStyle.copyWith(
            fontSize: 10.0,
          ),
        ),
      ],
    );
  }
}

// 일정 내용을 보여주는 위젯
class _Content extends StatelessWidget {
  final String content;   // 내용

  const _Content({
    Key? key,

    required this.content,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 최대한 넓게 확장
    return Expanded(
      child: Align(
        alignment: Alignment.centerLeft,   // 세로 중앙 + 왼쪽 정렬 
        child: Text(
          content,
        ),
      ),
    );
  }
}