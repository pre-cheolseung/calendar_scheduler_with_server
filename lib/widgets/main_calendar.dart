import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

import 'package:table_calendar/table_calendar.dart';

// 달력 위젯
class MainCalendar extends StatelessWidget {
  final DateTime selectedDate;   // 선택된 날짜
  final OnDaySelected onDaySelected;   // 날짜 선택 시 실행할 함수
  final CalendarFormat calendarFormat;   // 달력 형식
  final void Function(CalendarFormat format)? onFormatChanged;   // 스와이프 전환 콜백 
  final void Function(DateTime focusedDay)? onPageChanged;   // 달력 페이지(월) 이동 감지
  final List<dynamic> Function(DateTime day)? eventLoader;   // 이벤트 로더 (일정 유무 표시)

  const MainCalendar({
    super.key,

    required this.selectedDate,
    required this.onDaySelected,
    this.calendarFormat = CalendarFormat.month,
    this.onFormatChanged,
    this.onPageChanged,
    this.eventLoader,
  });

  @override
  Widget build(BuildContext context) {
    // 반복되는 박스 스타일
    final defaultBoxDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(6.0),
      color: LIGHT_GREY_COLOR,
      shape: BoxShape.rectangle,   // Default circle 해제
    );
    // 반복되는 글꼴 스타일
    final defaultTextStyle = TextStyle(
      color: DARK_GREY_COLOR,
      fontWeight: FontWeight.w600,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth.floorToDouble(),   // 소수점 픽셀 제거 (정수 너비로 고정)
          child: TableCalendar(
            // locale: 'ko_kr',   // 한국어로 언어 변경
            rowHeight: 56.0,   // 숫자와 점 사이 공간 확보
            calendarFormat: calendarFormat,   // 현재 월간 및 주간 모드 적용
            onFormatChanged: onFormatChanged,   // 상하 스와이프 전환 연결
            availableGestures: AvailableGestures.all,
            onDaySelected: onDaySelected,
            onPageChanged: onPageChanged,
            eventLoader: eventLoader,   // 달력에 이벤트 로더 연결
            // 날짜 선택 시 실행할 함수
            selectedDayPredicate: (date) =>   // 선택된 날짜를 구분할 로직
              date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day,
            focusedDay: selectedDate,   // 화면에 보여지는 날
            firstDay: DateTime(2000, 1, 1),   // 첫째 날
            lastDay: DateTime(2199, 12, 31),   // 마지막 날
            // 달력 최상단 스타일
            headerStyle: HeaderStyle(
              formatButtonVisible: false,   // 달력 크기 선택 옵션 삭제
              titleCentered: true,   // 제목 중앙에 위치
              // 제목 글꼴
              titleTextStyle: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
              )
            ),
            calendarStyle: CalendarStyle(
              isTodayHighlighted: false,
              defaultDecoration: defaultBoxDecoration,   // 기본 날짜
              weekendDecoration: defaultBoxDecoration,   // 주말 날짜
              todayDecoration: defaultBoxDecoration,     // 오늘 날짜
              outsideDecoration: defaultBoxDecoration,   // 이전/다음 달 날짜
              disabledDecoration: defaultBoxDecoration,  // 비활성 날짜
              // 선택된 날짜
              selectedDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0),
                shape: BoxShape.rectangle,   // Default circle 해제
                border: Border.all(
                  color: PRIMARY_COLOR,
                  width: 1.0,
                ),
              ),
              defaultTextStyle: defaultTextStyle,   // 기본 글꼴
              weekendTextStyle: defaultTextStyle,   // 주말 글꼴
              // 선택된 날짜
              selectedTextStyle: defaultTextStyle.copyWith(
                color: PRIMARY_COLOR,   // 선택된 날짜 글자색만 강조
              ),
              markersMaxCount: 1,   // 일정이 여러 개여도 점은 1개만 표시
              markerSize: 4.5,   // 점 크기
              markersAutoAligned: false,   // 자동 테두리 고정 해제
              markersAlignment: Alignment.bottomCenter,
              markersOffset: const PositionedOffset(bottom: 10.0),
              markerDecoration: const BoxDecoration(
                color: PRIMARY_COLOR,
                shape: BoxShape.circle,   // 마커 점은 동그라미로 표시
              ),
            ),
          ),
        );
      }
    );
  }
}