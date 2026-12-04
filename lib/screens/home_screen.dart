import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/delete_schedule_dialog.dart';
import 'package:calendar_scheduler/widgets/home_top_bar.dart';
import 'package:calendar_scheduler/widgets/main_calendar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';
import 'package:calendar_scheduler/widgets/schedule_search_sheet.dart';
import 'package:calendar_scheduler/widgets/today_banner.dart';
import 'package:calendar_scheduler/widgets/weekly_schedule_list.dart';

import 'package:provider/provider.dart';   // Provider 호출
import 'package:table_calendar/table_calendar.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;   // 기본값은 월간 달력(month), 전환 시 주간 달력(week)

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();   // Provider 변경이 있을 때마다 build 함수 재실행
    final selectedDate = provider.selectedDate;   // 선택된 날짜
    final schedules = provider.cache[selectedDate] ?? [];   // 선택된 날짜에 해당되는 일정들
    final isWeekMode = _calendarFormat == CalendarFormat.week;
    // 주간 모드일 때는 이번 주 7일 전체 일정 개수를 합산
    final weekTotalCount = RepeatDateHelper.getWeekDays(selectedDate)
        .fold<int>(0, (sum, day) => sum + (provider.cache[day]?.length ?? 0));

    return Scaffold(
      // 새 일정 버튼
      floatingActionButton: FloatingActionButton(
        backgroundColor: PRIMARY_COLOR,
        onPressed: () {
          // BottomSheet 열기
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isDismissible: true,   // 배경을 탭 했을 때 BottomSheet 닫기
            isScrollControlled: true,   // BottomSheet의 높이를 화면의 최대 높이로 정의하고 스크롤 가능하게 변경
            builder: (_) => ScheduleBottomSheet(
              selectedDate: selectedDate,   // 선택된 날짜를 전달
            ),
          );
        },
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      // 시스템 UI 피해서 UI 구현
      body: SafeArea(
        // 달력과 리스트를 세로로 배치
        child: Column(
          children: [
            // 상단 유틸리티 바 (Today 이동 + Month 및 Week 전환 + 일정 검색)
            HomeTopBar(
              selectedDate: selectedDate,
              calendarFormat: _calendarFormat,
              onTodayPressed: () {
                final today = RepeatDateHelper.normalizeDate(DateTime.now());
                onDaySelected(today, today, context);
              },
              onFormatToggled: () {
                setState(() {
                  _calendarFormat = _calendarFormat == CalendarFormat.month
                      ? CalendarFormat.week
                      : CalendarFormat.month;
                });
              },
              onSearchPressed: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (_) => const ScheduleSearchSheet(),
                );
              },
            ),
            // 달력 위젯 (일정이 있는 날짜에 마커 점 표시 + 월간 5줄 및 주간 1줄 전환 지원)
            MainCalendar(
              selectedDate: selectedDate,   // 선택된 날짜를 전달
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              // 날짜가 선택될 때마다 실행할 함수
              onDaySelected: (selectedDate, focusedDate) =>
                onDaySelected(selectedDate, focusedDate, context),
              // 달력을 좌우로 넘겨 다른 달로 이동할 때도 해당 월 전체 일정 수신
              onPageChanged: (focusedDay) {
                provider.getSchedulesForMonth(focusedDay);
                // 주간(Week) 모드일 때는 주를 넘기는 즉시 해당 주로 선택 날짜도 함께 이동
                if (_calendarFormat == CalendarFormat.week) {
                  onDaySelected(focusedDay, focusedDay, context);
                }
              },
              // 해당 날짜 캐시에 일정이 있으면 리스트 반환 (달력에 점 표시)
              eventLoader: (day) {
                final normalizedDate = RepeatDateHelper.normalizeDate(day);
                return provider.cache[normalizedDate] ?? [];
              },
            ),
            const SizedBox(height: 8.0),
            // 선택 날짜와 해당되는 일정을 보여주는 위젯
            TodayBanner(
              selectedDate: selectedDate,
              count: isWeekMode ? weekTotalCount : schedules.length,   // 일정 개수 입력
            ),
            const SizedBox(height: 8.0),
            // 남은 공간을 모두 차지해서 보여주는 일정 위젯
            Expanded(
              child: isWeekMode
                  ? WeeklyScheduleList(selectedDate: selectedDate)
                  // 화면에 보이는 값들만 렌더링하는 리스트
                  : ListView.builder(
                    itemCount: schedules.length,   // 리스트에 입력할 값들의 개수
                    itemBuilder: (context, index) {
                      final schedule = schedules[index];   // 현재 index에 해당되는 일정
                      bool deleteAll = false;
                      return Dismissible(
                        key: ValueKey(schedule.id),   // 유니크한 키 값
                        direction: DismissDirection.endToStart,   // 밀기 방향 (오른쪽에서 왼쪽)
                        // 삭제 전 반복 일정 여부 확인
                        confirmDismiss: (DismissDirection direction) async {
                          if (!provider.hasMatchingSchedules(schedule)) {
                            deleteAll = false;
                            return true;
                          }

                          final result = await DeleteScheduleDialog.show(context);
                          if (result == null) return false;

                          deleteAll = (result == 'All');
                          return true;
                        },
                        // 밀었을 때 실행할 함수
                        onDismissed: (DismissDirection direction) {
                          if (deleteAll) {
                            provider.deleteMatchingSchedules(schedule);
                          } else {
                            provider.deleteSchedule(
                              id: schedule.id,
                              date: selectedDate,
                            );
                          }
                        },
                        // 밀었을 때 뒤편에 보이는 빨간색 삭제 배경
                        background: Padding(
                          padding: const EdgeInsets.only(
                            bottom: 8.0,
                            left: 8.0,
                            right: 8.0,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B30),   // iOS 표준 시스템 레드
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20.0),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        // 카드를 탭하면 올라오는 수정 시트
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: 8.0,
                            left: 8.0,
                            right: 8.0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isDismissible: true,
                                isScrollControlled: true,
                                builder: (_) => ScheduleBottomSheet(
                                  selectedDate: selectedDate,
                                  existingSchedule: schedule,   // 탭한 일정 전달
                                ),
                              );
                            },
                            child: ScheduleCard(
                              startTime: schedule.startTime,
                              endTime: schedule.endTime,
                              content: schedule.content,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  // 날짜가 선택될 때마다 실행할 함수
  void onDaySelected(DateTime selectedDate, DateTime focusedDate, BuildContext context,) {
    final provider = context.read<ScheduleProvider>();

    provider.changeSelectedDate(date: selectedDate);
    provider.getSchedules(date: selectedDate);
  }
}