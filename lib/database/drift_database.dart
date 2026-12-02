import 'dart:io';

import 'package:calendar_scheduler/models/schedules.dart';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'drift_database.g.dart';   // Code Generation으로 생성될 파일

@DriftDatabase(
  tables: [
    Schedules,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());   // 필수 생성자

  // 데이터 조회, 변화 감지 및 시간순 정렬
  Stream<List<Schedule>> watchSchedules(DateTime date) =>
    (select(schedules)
      ..where((tbl) => tbl.date.equals(date))
      ..orderBy([
        // 1순위 : 시작 시간 빠른 순(오름차순) 정렬
        (tbl) => OrderingTerm.asc(tbl.startTime),
        // 2순위 : 시작 시간이 같다면 종료 시간 빠른 순 정렬
        (tbl) => OrderingTerm.asc(tbl.endTime),
      ]))
    .watch();

  // 일정 생성
  Future<int> createSchedule(SchedulesCompanion data) =>
    into(schedules).insert(data);

  // 일정 삭제
  Future<int> removeSchedule(int id) =>
    (delete(schedules)..where((tbl) => tbl.id.equals(id))).go();

  // 필수 스키마 버전 지정 (테이블 구조가 바뀔 때마다 1씩 상승)
  @override
  int get schemaVersion => 1;
}

// SQLite 데이터베이스 파일을 기기 내부 저장소에 연결하는 함수
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // 데이터베이스 파일을 저장할 폴더
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));

    return NativeDatabase(file);
  });
}