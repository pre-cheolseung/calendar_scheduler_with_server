import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/custom_snack_bar.dart';
import 'package:calendar_scheduler/widgets/custom_text_field.dart';
import 'package:calendar_scheduler/widgets/custom_time_picker.dart';
import 'package:calendar_scheduler/widgets/repeat_selector.dart';

import 'package:provider/provider.dart';

// 일정 BottomSheet (생성 및 수정 공용)
class ScheduleBottomSheet extends StatefulWidget {
  final DateTime selectedDate;   // 선택된 날짜 상위 위젯에서 수신
  final ScheduleModel? existingSchedule;   // 수정할 일정 (null이면 새 일정 생성)

  const ScheduleBottomSheet({
    super.key,

    required this.selectedDate,
    this.existingSchedule,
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
  bool _isLoading = false;   // 저장 중 로딩 상태 변수

  @override
  void initState() {
    super.initState();

    // 수정 모드일 경우 기존 일정의 시간과 내용을 초깃값으로 세팅
    if (widget.existingSchedule != null) {
      startTime = widget.existingSchedule!.startTime;
      endTime = widget.existingSchedule!.endTime;
      content = widget.existingSchedule!.content;
    }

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

    // PopScope로 로딩 중 안드로이드 뒤로가기 버튼 차단
    return PopScope(
      canPop: !_isLoading,
      // BottomSheet 위에서도 SnackBar가 가려지지 않도록 투명 Scaffold로 감쌈
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Builder(
          builder: (scaffoldContext) {
            return Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // 로딩 중일 때는 바깥 빈 공간 터치로 닫히는 것을 차단하고 아닐 때는 홈 화면으로 복귀
                  onTap: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () {},   // 시트 내부 터치 시 닫힘 방지
                      // 텍스트 필드를 한 번에 관리할 수 있는 폼
                      child: Form(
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
                                  // 시작 시간 & 종료 시간 선택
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
                                  RepeatSelector(
                                    selectedDate: widget.selectedDate,
                                    repeatType: _repeatType,
                                    repeatEndDate: _repeatEndDate,
                                    onRepeatTypeChanged: (type) {
                                      setState(() {
                                        _repeatType = type;
                                      });
                                    },
                                    onEndDateChanged: (date) {
                                      setState(() {
                                        _repeatEndDate = date;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 12.0),
                                  // 일정 내용 입력창
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Content',
                                      isTime: false,
                                      initialValue: widget.existingSchedule?.content,   // 기존 내용을 미리 입력
                                      onSaved: (String? val) {
                                        content = val;   // 저장이 실행되면 content 변수에 텍스트 필드 값 저장
                                      },
                                      validator: contentValidator,   // 검증 함수
                                    ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  // 저장 및 수정 버튼 (로딩 중 중복 클릭 방지)
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      // 함수에 context 전달
                                      onPressed: _isLoading
                                          ? null
                                          : () => onSavePressed(scaffoldContext),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: PRIMARY_COLOR,   // 버튼 배경색
                                        foregroundColor: Colors.white,   // 버튼 글자색
                                        elevation: 0,   // 그림자를 빼서 플랫하고 모던한 느낌
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12.0),   // 입력창과 동일한 12.0 둥근 모서리
                                        ),
                                      ),
                                      // 버튼 텍스트 분기 ('Update' vs 'Save')
                                      child: Text(
                                        widget.existingSchedule != null ? 'Update' : 'Save',
                                        style: const TextStyle(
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
                      ),
                    ),
                  ),
                ),
                // 로딩 중일 때 전체 화면 터치 차단 및 중앙 프로그레스 바 표시
                if (_isLoading)
                  Positioned.fill(
                    child: AbsorbPointer(
                      child: Container(
                        color: Colors.black26,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(24.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: PRIMARY_COLOR,
                                ),
                                SizedBox(height: 16.0),
                                Text(
                                  'Saving schedules...',
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void onSavePressed(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();

      // debugPrint('startTime : $startTime');   // 시작 시간 출력
      // debugPrint('endTime : $endTime');   // 종료 시간 출력
      // debugPrint('content : $content');   // 내용 출력

      if (endTime < startTime) {
        CustomSnackBar.show(
          context,
          message: 'End time must be after start time!',
        );

        return;
      }

      // 로딩 시작 (터치 차단 및 프로그레스 바 표시)
      setState(() {
        _isLoading = true;
      });

      try {
        final provider = context.read<ScheduleProvider>();

        if (widget.existingSchedule != null) {
          if (_repeatType == RepeatType.none) {
            // 반복이 없으면 기존 일정 1개만 수정
            await provider.updateSchedule(
              oldSchedule: widget.existingSchedule!,
              newSchedule: widget.existingSchedule!.copyWith(
                startTime: startTime,
                endTime: endTime,
                content: content!,
              ),
            );
          } else {
            // 반복 선택하면 기존 일정 삭제 후 해당 날짜부터 반복 일정으로 일괄 전환
            await provider.deleteSchedule(
              id: widget.existingSchedule!.id,
              date: widget.existingSchedule!.date,
            );
            await provider.createRepeatedSchedules(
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
          }
        } else {
          // 새 일정 생성
          await provider.createRepeatedSchedules(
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
        }

        // 비동기 작업 완료 후 위젯이 여전히 화면에 있을 때만 홈 화면으로 복귀
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      } finally {
        // 에러가 발생해 화면이 안 닫혔을 때도 로딩 상태를 안전하게 해제
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  // 시간 검증 함수
  // String? timeValidator(String? val) {
  //   // null이거나 공백 또는 빈 글자인 경우 모두 차단
  //   if (val == null || val.trim().isEmpty) {
  //     return 'Please enter the value!';
  //   }

  //   final number = int.tryParse(val);   // try-catch 없이 안전하게 숫자로 변환

  //   if (number == null) {
  //     return 'Please enter a number!';
  //   }

  //   if (number < 0 || number > 24) {
  //     return 'Please enter 0 ~ 24!';
  //   }
  //   return null;
  // }

  // 내용 검증 함수
  String? contentValidator(String? val) {
    if (val == null || val.isEmpty) {
      return 'Please enter the content!';
    }

    return null;
  }
}

