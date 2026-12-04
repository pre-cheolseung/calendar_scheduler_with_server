import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';
import 'package:calendar_scheduler/widgets/custom_time_picker.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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

  int startTime = 9;   // 시작 시간 저장 변수
  int endTime = 10;   // 종료 시간 저장 변수
  String? content;   // 일정 내용 저장 변수

  RepeatType _repeatType = RepeatType.none;   // 선택된 일정 반복 주기
  late DateTime _repeatEndDate;   // 일정 반복 종료 날짜

  @override
  void initState() {
    super.initState();
    // 기본 일정 반복 종료일은 시작일로부터 7일 뒤로 초기화
    _repeatEndDate = DateTime.utc(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day + 7,
    );
  }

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
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
          ),
          // 키보드와 일정 반복 UI 공간 확보를 위해 높이를 화면의 62%로 조정
          height: MediaQuery.of(context).size.height * 0.62 + bottomInset,
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 12.0,
              bottom: bottomInset + 8.0,   // 패딩에 키보드 높이 추가해서 위젯이 전반적으로 상승
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 드래그 핸들 바(손잡이)
                Center(
                  child: Container(
                    width: 40.0,
                    height: 4.0,
                    margin: const EdgeInsets.only(bottom: 16.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomTimePicker(
                        label: 'Start time',
                        selectedHour: startTime,
                        onChanged: (pickedHour) {
                          setState(() {
                            startTime = pickedHour;
                            // 종료 시간이 시작 시간보다 이르면 자동으로 +1시간 보정
                            if (endTime <= startTime && startTime < 24) {
                              endTime = startTime + 1;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: CustomTimePicker(
                        label: 'End time',
                        selectedHour: endTime,
                        onChanged: (pickedHour) {
                          setState(() {
                            endTime = pickedHour;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                // 일정 반복 주기 선택 영역
                const Text(
                  'Repeat',
                  style: TextStyle(
                    color: PRIMARY_COLOR,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: RepeatType.values.map((type) {
                      final isSelected = _repeatType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(type.label),
                          selected: isSelected,
                          selectedColor: PRIMARY_COLOR,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _repeatType = type;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // '안 함'이 아닐 때만 종료 날짜 선택 버튼 표시
                if (_repeatType != RepeatType.none) ...[
                  const SizedBox(height: 8.0),
                  InkWell(
                    onTap: _pickRepeatEndDate,
                    borderRadius: BorderRadius.circular(8.0),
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
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Row(
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd').format(_repeatEndDate),
                                style: const TextStyle(
                                  color: PRIMARY_COLOR,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4.0),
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
                const SizedBox(height: 12.0),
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
                const SizedBox(height: 8.0),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => onSavePressed(context),   // 함수에 context 전달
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

  // 일정 반복 종료 날짜 선택 달력 팝업
  Future<void> _pickRepeatEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _repeatEndDate.isBefore(widget.selectedDate)
          ? widget.selectedDate
          : _repeatEndDate,
      firstDate: widget.selectedDate,
      // 과도한 데이터 생성 방지를 위해 최대 1년 후까지만 선택 허용
      lastDate: DateTime(
        widget.selectedDate.year + 1,
        widget.selectedDate.month,
        widget.selectedDate.day,
      ),
    );

    if (picked != null) {
      setState(() {
        _repeatEndDate = DateTime.utc(picked.year, picked.month, picked.day);
      });
    }
  }

  void onSavePressed(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      // debugPrint('startTime : $startTime');   // 시작 시간 출력
      // debugPrint('endTime : $endTime');   // 종료 시간 출력
      // debugPrint('content : $content');   // 내용 출력

      // 일정 생성
      context.read<ScheduleProvider>().createRepeatedSchedules(
        baseSchedule: ScheduleModel(
          id: 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
          date: widget.selectedDate,
          startTime: startTime,
          endTime: endTime,
          content: content!,
        ),
        repeatType: _repeatType,
        endDate: _repeatEndDate,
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

