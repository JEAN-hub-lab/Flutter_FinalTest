import 'dart:io';
import 'package:flutter/material.dart';
import '../helpers/db.dart';

class IncidentListPage extends StatefulWidget {
  const IncidentListPage({super.key});
  @override
  State<IncidentListPage> createState() => _IncidentListPageState();
}

class _IncidentListPageState extends State<IncidentListPage> {
  List<Map<String, dynamic>> listData = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    var database = await DB.db;
    // 4.2/3 JOIN เอาชื่อมาโชว์โนไอดี
    listData = await database.rawQuery('''
      SELECT r.*, p.station_name, v.type_name 
      FROM incident_report r
      JOIN polling_station p ON r.station_id = p.station_id
      JOIN violation_type v ON r.type_id = v.type_id
    ''');
    setState(() {});
  }

  void deleteReport(int id) {
    // 4.6 เด้งยืนยันก่อนลบ
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm'),
      content: const Text('Are you sure you want to delete this?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () async {
          var database = await DB.db;
          await database.delete('incident_report', where: 'report_id = ?', whereArgs: [id]); // 4.7
          Navigator.pop(ctx);
          fetchData(); // 4.8 อัปเดต list ทันที
        }, child: const Text('Delete', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Incident List')),
      body: ListView.builder(
        itemCount: listData.length,
        itemBuilder: (context, index) {
          var item = listData[index];
          String photoPath = item['evidence_photo'].toString();
          return ListTile(
            // 4.4 โชว์รูปเล็กๆ
            leading: photoPath.isNotEmpty && photoPath != 'null' ? Image.file(File(photoPath), width: 50, height: 50, fit: BoxFit.cover) : const Icon(Icons.image_not_supported),
            title: Text(item['type_name']),
            subtitle: Text(item['station_name']),
            trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => deleteReport(item['report_id'])),//ปุ่ม
          );
        },
      ),
    );
  }
}
