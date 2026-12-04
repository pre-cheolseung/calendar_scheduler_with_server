import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class CustomTimePicker extends StatelessWidget {
  final String label;   // 라벨 ('Start time', 'End time')
  final int selectedHour;   // 현재 선택된 시간 (0 ~ 24)
  final ValueChanged<int> onChanged;   // 시간 선택 완료 시 실행할 콜백

  const CustomTimePicker({
    super.key,

    required this.label,
    required this.selectedHour,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: PRIMARY_COLOR,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),
        InkWell(
          onTap: () => _showWheelPicker(context),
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
                Text(
                  '${selectedHour.toString().padLeft(2, '0')}:00',
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Icon(
                  Icons.access_time,
                  color: PRIMARY_COLOR,
                  size: 18.0,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 스크롤 휠 시간 선택 팝업 (실시간 반영 + 빈 공간 탭 시 유지)
  void _showWheelPicker(BuildContext context) {
    final initialHour = selectedHour;   // Cancel 시 되돌릴 원래 시간 기억

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return SizedBox(
          height: 250.0,
          child: Column(
            children: [
              // 상단 취소 및 완료 버튼 바
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        onChanged(initialHour);   // 취소 누르면 원래 시간으로 복구
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const Text(
                      'Select Time',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),   // 이미 실시간 반영되었으므로 닫기만 실행
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          color: PRIMARY_COLOR,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1.0),
              // 시간 스크롤 휠 (0 ~ 24시)
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40.0,
                  scrollController: FixedExtentScrollController(initialItem: selectedHour),
                  onSelectedItemChanged: (index) {
                    onChanged(index);   // 휠을 돌리는 즉시 실시간 반영
                  },
                  children: List.generate(25, (index) {
                    return Center(
                      child: Text(
                        '${index.toString().padLeft(2, '0')}:00',
                        style: const TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}