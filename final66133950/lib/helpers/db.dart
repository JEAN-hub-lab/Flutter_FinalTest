import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DB {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    var path = join(await getDatabasesPath(), 'election.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE polling_station(station_id INTEGER PRIMARY KEY, station_name TEXT, zone TEXT, province TEXT)');
      await db.execute('CREATE TABLE violation_type(type_id INTEGER PRIMARY KEY, type_name TEXT, severity TEXT)');
      await db.execute('CREATE TABLE incident_report(report_id INTEGER PRIMARY KEY AUTOINCREMENT, station_id INTEGER, type_id INTEGER, reporter_name TEXT, description TEXT, evidence_photo TEXT, timestamp TEXT, ai_result TEXT, ai_confidence REAL, FOREIGN KEY(station_id) REFERENCES polling_station(station_id), FOREIGN KEY(type_id) REFERENCES violation_type(type_id))');

      // 1.5 ผ่านๆ
      await db.insert('polling_station', {'station_id': 101, 'station_name': 'โรงเรียนวัดพระมหาธาตุ', 'zone': 'เขต 1', 'province': 'นครศรีธรรมราช'});
      await db.insert('polling_station', {'station_id': 102, 'station_name': 'เต็นท์หน้าตลาดท่าวัง', 'zone': 'เขต 1', 'province': 'นครศรีธรรมราช'});
      await db.insert('polling_station', {'station_id': 103, 'station_name': 'ศาลากลางหมู่บ้านคีรีวง', 'zone': 'เขต 2', 'province': 'นครศรีธรรมราช'});
      await db.insert('polling_station', {'station_id': 104, 'station_name': 'หอประชุมอำเภอทุ่งสง', 'zone': 'เขต 3', 'province': 'นครศรีธรรมราช'});

      await db.insert('violation_type', {'type_id': 1, 'type_name': 'ซื้อสิทธิ์ขายเสียง', 'severity': 'High'});
      await db.insert('violation_type', {'type_id': 2, 'type_name': 'ขนคนไปลงคะแนน', 'severity': 'High'});
      await db.insert('violation_type', {'type_id': 3, 'type_name': 'หาเสียงเกินเวลา', 'severity': 'Medium'});
      await db.insert('violation_type', {'type_id': 4, 'type_name': 'ทำลายป้ายหาเสียง', 'severity': 'Low'});
    });
    return _db!;
  }
}

