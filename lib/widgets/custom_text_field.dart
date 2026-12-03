import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class CustomTextField extends StatelessWidget {
  final String label;   // 텍스트 필드 제목
  final bool isTime;   // 시간을 선택하는 텍스트 필드인지 여부
  final FormFieldSetter<String> onSaved;   // 폼 저장 시 실행할 함수
  final FormFieldValidator<String> validator;   // 폼 검증 시 실행할 함수
  final String? initialValue;   // 수정 시 기존 값을 불러오기 위한 초깃값

  const CustomTextField({
    super.key,

    required this.label,
    required this.isTime,
    required this.onSaved,
    required this.validator,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    // 공통 테두리 스타일 정의
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.0),   // 둥근 모서리
      borderSide: BorderSide(
        color: Colors.grey.shade200,   // 평소엔 아주 연한 테두리
        width: 1.0,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: PRIMARY_COLOR,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6.0),   // 라벨과 입력창 사이 여백 추가
        Expanded(
          flex: isTime ? 0 : 1,
          child: TextFormField(
            onSaved: onSaved,   // 폼 저장 시 실행할 함수
            validator: validator,   // 폼 검증 시 실행할 함수
            initialValue: initialValue,
            cursorColor: PRIMARY_COLOR,   // 커서도 메인 컬러로 통일
            expands: !isTime,
            // Content(여러 줄)일 때 글자가 상단부터 시작하도록 정렬
            textAlignVertical: isTime ? TextAlignVertical.center : TextAlignVertical.top,
            keyboardType: isTime ? TextInputType.number : TextInputType.multiline,
            maxLines: isTime ? 1 : null,
            inputFormatters: isTime
                ? [
                    FilteringTextInputFormatter.digitsOnly,
                  ]
                : [],
            style: const TextStyle(
              fontSize: 15.0,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF5F6F8),   // 연회색 배경
              isDense: true,   // 기본 여백 축소
              // 내부 여백을 넉넉하게 주어 답답함 해소
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: isTime ? 10.0 : 12.0,
              ),
              hintText: isTime ? '0 ~ 24' : 'Please enter the content!',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14.0,
              ),
              suffixText: isTime ? "o'clock" : null,
              suffixStyle: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
              // 상태별 테두리 스타일
              border: baseBorder,
              enabledBorder: baseBorder,
              focusedBorder: baseBorder.copyWith(
                borderSide: BorderSide(
                  color: PRIMARY_COLOR,   // 터치(포커스) 시 메인 컬러 테두리 강조
                  width: 1.5,
                ),
              ),
              errorBorder: baseBorder.copyWith(
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 1.0,
                ),
              ),
              // 에러 상태에서 포커스(터치)했을 때도 둥근 빨간 테두리 유지
              focusedErrorBorder: baseBorder.copyWith(
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}