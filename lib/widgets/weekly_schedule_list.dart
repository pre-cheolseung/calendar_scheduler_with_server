import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/delete_schedule_dialog.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class WeeklyScheduleList extends StatelessWidget {
  final DateTime selectedDate;

  const WeeklyScheduleList({
    super.key,

    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();
    final weekDays = RepeatDateHelper.getWeekDays(selectedDate);

    // 이번 주 7일 중 일정이 있는 날짜만 수집 (일정이 아예 없으면 안내 문구 표시)
    final daysWithSchedules = weekDays
        .map((day) => (day: day, schedules: provider.cache[day] ?? []))
        .where((entry) => entry.schedules.isNotEmpty)
        .toList();

    if (daysWithSchedules.isEmpty) {
      return Center(
        child: Text(
          'No schedules for this week!',
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 15.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80.0),   // 우측 하단 + 버튼에 가리지 않게 여백 확보
      itemCount: daysWithSchedules.length,
      itemBuilder: (context, groupIndex) {
        final day = daysWithSchedules[groupIndex].day;
        final schedules = daysWithSchedules[groupIndex].schedules;
        final isSelectedDay = day == selectedDate;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 날짜별 소제목 헤더 (12. 04 (Fri))
            Padding(
              padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 6.0),
              child: Row(
                children: [
                  Container(
                    width: 6.0,
                    height: 6.0,
                    decoration: BoxDecoration(
                      color: isSelectedDay ? PRIMARY_COLOR : Colors.grey.shade400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    DateFormat('MM. dd (E)', 'en_US').format(day),
                    style: TextStyle(
                      color: isSelectedDay ? PRIMARY_COLOR : DARK_GREY_COLOR,
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    '${schedules.length}',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // 해당 날짜의 일정 카드 리스트
            ...schedules.map((schedule) => _buildScheduleItem(context, provider, schedule)),
          ],
        );
      },
    );
  }

  Widget _buildScheduleItem(
    BuildContext context,
    ScheduleProvider provider,
    ScheduleModel schedule,
  ) {
    bool deleteAll = false;

    return Dismissible(
      key: ValueKey(schedule.id),
      direction: DismissDirection.endToStart,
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
      onDismissed: (DismissDirection direction) {
        if (deleteAll) {
          provider.deleteMatchingSchedules(schedule);
        } else {
          provider.deleteSchedule(
            id: schedule.id,
            date: schedule.date,
          );
        }
      },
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
        child: GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isDismissible: true,
              isScrollControlled: true,
              builder: (_) => ScheduleBottomSheet(
                selectedDate: schedule.date,
                existingSchedule: schedule,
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
  }
}