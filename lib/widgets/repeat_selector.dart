import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';

import 'package:intl/intl.dart';

class RepeatSelector extends StatelessWidget {
  final DateTime selectedDate;   // 일정 시작 날짜 (종료일 선택 범위 기준)
  final RepeatType repeatType;   // 현재 선택된 반복 주기
  final DateTime repeatEndDate;   // 현재 선택된 반복 종료 날짜
  final ValueChanged<RepeatType> onRepeatTypeChanged;   // 반복 주기 변경 콜백
  final ValueChanged<DateTime> onEndDateChanged;   // 종료 날짜 변경 콜백

  const RepeatSelector({
    super.key,

    required this.selectedDate,
    required this.repeatType,
    required this.repeatEndDate,
    required this.onRepeatTypeChanged,
    required this.onEndDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Repeat',
          style: TextStyle(
            color: PRIMARY_COLOR,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),
        // 반복 주기 선택 칩 리스트
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: RepeatType.values.map((type) {
              final isSelected = repeatType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(type.label),
                  selected: isSelected,
                  selectedColor: PRIMARY_COLOR,
                  backgroundColor: const Color(0xFFF5F6F8),
                  side: BorderSide(
                    color: isSelected ? PRIMARY_COLOR : Colors.grey.shade200,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => onRepeatTypeChanged(type),
                ),
              );
            }).toList(),
          ),
        ),
        // 'None'이 아닐 때만 종료 날짜 선택 버튼 표시
        if (repeatType != RepeatType.none) ...[
          const SizedBox(height: 8.0),
          InkWell(
            onTap: () => _pickRepeatEndDate(context),
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6F8),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'End date',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        DateFormat('yyyy-MM-dd').format(repeatEndDate),
                        style: const TextStyle(
                          color: PRIMARY_COLOR,
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      const Icon(
                        Icons.calendar_today,
                        color: PRIMARY_COLOR,
                        size: 16.0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // 일정 반복 종료 날짜 선택 달력 팝업
  Future<void> _pickRepeatEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: repeatEndDate.isBefore(selectedDate)
          ? selectedDate
          : repeatEndDate,
      firstDate: selectedDate,
      // 과도한 데이터 생성 방지를 위해 최대 1년 후까지만 선택 허용
      lastDate: DateTime(
        selectedDate.year + 1,
        selectedDate.month,
        selectedDate.day,
      ),
    );

    if (picked != null) {
      onEndDateChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }
}