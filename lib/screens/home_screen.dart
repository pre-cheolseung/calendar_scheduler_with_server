import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/database/drift_database.dart';
import 'package:calendar_scheduler/widgets/main_calendar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';
import 'package:calendar_scheduler/widgets/today_banner.dart';

import 'package:get_it/get_it.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  // State<HomeScreen> createState() => _HomeScreenState();
  State<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.utc(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 새 일정 버튼
      floatingActionButton: FloatingActionButton(
        backgroundColor: PRIMARY_COLOR,
        onPressed: () {
          // BottomSheet 열기
          showModalBottomSheet(
            context: context,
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
            // 달력 위젯
            MainCalendar(
              selectedDate: selectedDate,   // 선택된 날짜를 전달
              onDaySelected: onDaySelected,   // 날짜가 선택될 때마다 실행할 함수
            ),
            const SizedBox(height: 8.0),
            // 일정을 Stream으로 수신
            StreamBuilder(
              stream: GetIt.I<LocalDatabase>().watchSchedules(selectedDate),
              builder: (context, snapshot) {
                // 선택 날짜와 해당되는 일정을 보여주는 위젯
                return TodayBanner(
                  selectedDate: selectedDate,
                  count: snapshot.data?.length ?? 0,   // 일정 개수 입력
                );
              },
            ),
            const SizedBox(height: 8.0),
            // 남은 공간을 모두 차지해서 보여주는 일정 위젯
            Expanded(
              // 일정 정보가 Stream으로 제공되기 때문에 StreamBuilder 사용
              child: StreamBuilder<List<Schedule>>(
                stream: GetIt.I<LocalDatabase>().watchSchedules(selectedDate),
                builder: (context, snapshot) {
                  // 데이터가 없을 경우
                  if (!snapshot.hasData) {
                    return Container();
                  }
                  // 화면에 보이는 값들만 렌더링하는 리스트
                  return ListView.builder(
                    itemCount: snapshot.data!.length,   // 리스트에 입력할 값들의 개수
                    itemBuilder: (context, index) {
                      final schedule = snapshot.data![index];   // 현재 index에 해당되는 일정
                      // 좌우로 패딩을 추가해서 UI 개선
                      return Dismissible(
                        key: ObjectKey(schedule.id),   // 유니크한 키 값
                        direction: DismissDirection.endToStart,   // 밀기 방향 (오른쪽에서 왼쪽)
                        // 밀었을 때 실행할 함수
                        onDismissed: (DismissDirection direction) {
                          GetIt.I<LocalDatabase>().removeSchedule(schedule.id);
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
                              color: const Color(0xFFFF3B30),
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
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: 8.0,
                            left: 8.0,
                            right: 8.0,
                          ),
                          child: ScheduleCard(
                            startTime: schedule.startTime,
                            endTime: schedule.endTime,
                            content: schedule.content,
                          ),
                        ),
                      );
                    },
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
  void onDaySelected(DateTime selectedDate, DateTime focusedDate) {
    // 상태 변경 시 setState() 함수 실행
    // 값 변경 시 build() 함수 재실행
    // Clean -> setState() -> Dirty -> build() -> Clean
    setState(() {
      this.selectedDate = selectedDate;
    });
  }
}