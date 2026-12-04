// 일정 반복 주기
enum RepeatType {
  none('None'),
  daily('Daily'),
  weekdays('Weekdays'),
  weekly('Weekly'),
  monthly('Monthly');

  final String label;
  const RepeatType(this.label);
}