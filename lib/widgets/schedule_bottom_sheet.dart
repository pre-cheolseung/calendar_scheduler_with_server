import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/database/drift_database.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';

// material.dart 패키지의 Column 클래스와 중복되므로 drift.dart 패키지에서는 Column 클래스 숨김
import 'package:drift/drift.dart' hide Column;
import 'package:get_it/get_it.dart';

// 일정 BottomSheet
class ScheduleBottomSheet extends StatefulWidget {
  final DateTime selectedDate;   // 선택된 날짜 상위 위젯에서 수신

  const ScheduleBottomSheet({
    super.key,

    required this.selectedDate,
  });

  @override
  State<ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<ScheduleBottomSheet> {
  final GlobalKey<FormState> formKey = GlobalKey();   // 폼 상태를 관리하는 키

  int? startTime;   // 시작 시간 저장 변수
  int? endTime;   // 종료 시간 저장 변수
  String? content;   // 일정 내용 저장 변수

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;   // 키보드 높이

    // 텍스트 필드를 한 번에 관리할 수 있는 폼
    return Form(
      key: formKey,   // Form을 조작하는 키 값
      child: SafeArea(
        bottom: false,   // Bottom overflowed 경고 방지
        child: Container(
          // color 대신 decoration으로 배경색과 상단 둥근 모서리 지정
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20.0),
            ),
          ),
          height: MediaQuery.of(context).size.height / 2 + bottomInset,   //  화면 반 높이에 키보드 높이 추가
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 12.0,
              bottom: bottomInset + 8.0,   // 패딩에 키보드 높이 추가해서 위젯이 전반적으로 상승
            ),
            child: Column(
              children: [
                // 드래그 핸들 바(손잡이)
                Container(
                  width: 40.0,
                  height: 4.0,
                  margin: const EdgeInsets.only(bottom: 16.0),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Start time',
                        isTime: true,
                        onSaved: (String? val) {
                          startTime = int.parse(val!);   // 저장이 실행되면 startTime 변수에 텍스트 필드 값 저장
                        },
                        validator: timeValidator,   // 검증 함수
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: CustomTextField(
                        label: 'End time',
                        isTime: true,
                        onSaved: (String? val) {
                          endTime = int.parse(val!);   // 저장이 실행되면 endTime 변수에 텍스트 필드 값 저장
                        },
                        validator: timeValidator,   // 검증 함수
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Expanded(
                  child: CustomTextField(
                    label: 'Content',
                    isTime: false,
                    onSaved: (String? val) {
                      content = val;   // 저장이 실행되면 content 변수에 텍스트 필드 값 저장
                    },
                    validator: contentValidator,   // 검증 함수
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onSavePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PRIMARY_COLOR,   // 버튼 배경색
                      foregroundColor: Colors.white,   // 버튼 글자색
                      elevation: 0,   // 그림자를 빼서 플랫하고 모던한 느낌
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),   // 입력창과 동일한 12.0 둥근 모서리
                      ),
                    ),
                    child: Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void onSavePressed() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      // debugPrint('startTime : $startTime');   // 시작 시간 출력
      // debugPrint('endTime : $endTime');   // 종료 시간 출력
      // debugPrint('content : $content');   // 내용 출력

      // 일정 생성
      await GetIt.I<LocalDatabase>().createSchedule(
        SchedulesCompanion(
          // 변수 앞 느낌표 (!변수) — 논리 부정(NOT)
          // 변수 뒤 느낌표 (변수!) — Null 단언 연산자
          date: Value(widget.selectedDate),
          startTime: Value(startTime!),
          endTime: Value(endTime!),
          content: Value(content!),
        ),
      );

      Navigator.of(context).pop();   // 일정 생성 후 화면 복귀
    }
  }

  // 시간 검증 함수
  String? timeValidator(String? val) {
    // null이거나 공백 또는 빈 글자인 경우 모두 차단
    if (val == null || val.trim().isEmpty) {
      return 'Please enter the value!';
    }

    final number = int.tryParse(val);   // try-catch 없이 안전하게 숫자로 변환

    if (number == null) {
      return 'Please enter a number!';
    }

    if (number < 0 || number > 24) {
      return 'Please enter 0 ~ 24!';
    }
    return null;
  }

  // 내용 검증 함수
  String? contentValidator(String? val) {
    if (val == null || val.isEmpty) {
      return 'Please enter the content!';
    }

    return null;
  }
}