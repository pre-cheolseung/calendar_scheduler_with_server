class ScheduleModel {
  final String id;
  final DateTime date;
  final int startTime;
  final int endTime;
  final String content;

  ScheduleModel({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.content,
  });

  // JSON으로부터 모델을 만들어내는 생성자
  ScheduleModel.fromJson({
    required Map<String, dynamic> json,
  }) : id = json['id'],
      date = DateTime.parse(json['date']),
      startTime = json['startTime'],
      endTime = json['endTime'],
      content = json['content'];

  // 모델을 다시 JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'id' : id,
      'date' : '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}',
      'startTime' : startTime,
      'endTime' : endTime,
      'content' : content,
    };
  }

  // 현재 모델을 특정 속성만 변환해서 새로 생성
  // 입력하지 않은 값들은 그대로 보존하고 입력해 준 값들만 새로 저장
  ScheduleModel copyWith({
    String? id,
    DateTime? date,
    int? startTime,
    int? endTime,
    String? content,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      content: content ?? this.content,
    );
  }
}