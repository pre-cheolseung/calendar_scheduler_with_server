import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 반복 일정 삭제 선택 팝업
class DeleteScheduleDialog extends StatelessWidget {
  const DeleteScheduleDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const DeleteScheduleDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
  }
}