import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/main_calendar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';
import 'package:calendar_scheduler/widgets/schedule_search_sheet.dart';
import 'package:calendar_scheduler/widgets/today_banner.dart';

import 'package:provider/provider.dart';   // Provider 호출

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();   // Provider 변경이 있을 때마다 build 함수 재실행
    final selectedDate = provider.selectedDate;   // 선택된 날짜
    final schedules = provider.cache[selectedDate] ?? [];   // 선택된 날짜에 해당되는 일정들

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
            // 상단 유틸리티 바 (Today 이동 버튼 + 일정 검색 버튼)
            Padding(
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
                      onTap: () {
                        final now = DateTime.now();
                        final today = DateTime.utc(now.year, now.month, now.day);
                        onDaySelected(today, today, context);
                      },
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
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => const ScheduleSearchSheet(),
                      );
                    },
                    icon: const Icon(Icons.search, color: Colors.black87),
                    tooltip: 'Search schedules',
                  ),
                ],
              ),
            ),
            // 달력 위젯 (일정이 있는 날짜에 마커 점 표시)
            MainCalendar(
              selectedDate: selectedDate,   // 선택된 날짜를 전달
              // 날짜가 선택될 때마다 실행할 함수
              onDaySelected: (selectedDate, focusedDate) =>
                onDaySelected(selectedDate, focusedDate, context),
              // 해당 날짜 캐시에 일정이 있으면 리스트 반환 (달력에 점 표시)
              eventLoader: (day) {
                final normalizedDate = DateTime.utc(day.year, day.month, day.day);

                return provider.cache[normalizedDate] ?? [];
              },
            ),
            const SizedBox(height: 8.0),
            // 선택 날짜와 해당되는 일정을 보여주는 위젯
            TodayBanner(
              selectedDate: selectedDate,
              count: schedules.length,   // 일정 개수 입력
            ),
            const SizedBox(height: 8.0),
            // 남은 공간을 모두 차지해서 보여주는 일정 위젯
            Expanded(
              // 화면에 보이는 값들만 렌더링하는 리스트
              child: ListView.builder(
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

                      final result = await _showDeleteDialog(context);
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

  // 선택된 날짜가 오늘인지 확인하는 함수
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
  }

  // 반복 일정 삭제 선택 팝업
  Future<String?> _showDeleteDialog(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Text(
            'Delete Schedule',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'This looks like a recurring schedule.\n'
            'How would you like to delete it?',
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('Single'),
              child: const Text(
                'This only',
                style: TextStyle(
                  color: PRIMARY_COLOR,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('All'),
              child: const Text(
                'All recurring',
                style: TextStyle(
                  color: Color(0xFFFF3B30),   // iOS 표준 시스템 레드
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}