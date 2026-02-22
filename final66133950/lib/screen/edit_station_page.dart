import 'package:flutter/material.dart';
import '../helpers/db.dart';

class EditStationPage extends StatefulWidget {
  const EditStationPage({super.key});
  @override
  State<EditStationPage> createState() => _EditStationPageState();
}

class _EditStationPageState extends State<EditStationPage> {
  List<Map<String, dynamic>> stations = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {
    var database = await DB.db;
    stations = await database.query('polling_station');
    setState(() {});
  }

  void editDialog(Map<String, dynamic> stat) {
    var txtCtrl = TextEditingController(text: stat['station_name']);
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: const Text('Edit Station'),
        content: TextField(controller: txtCtrl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () async {
            String newName = txtCtrl.text.trim();
            // 3.2 คำนำหน้า ผ่าน
            List<String> validWords = ['โรงเรียน', 'วัด', 'เต็นท์', 'ศาลา', 'หอประชุม'];
            bool isValid = validWords.any((w) => newName.startsWith(w));
            if (!isValid) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: ชื่อต้องขึ้นต้นด้วย โรงเรียน, วัด, เต็นท์, ศาลา, หอประชุม')));
              return;
            }

            var database = await DB.db;
            // 3.3 เช็คชื่อซ้ำ ผ่าน
            var checkDup = await database.rawQuery("SELECT COUNT(*) as c FROM polling_station WHERE station_name = '$newName' AND station_id != ${stat['station_id']}");
            if (checkDup[0]['c'] as int > 0) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: ชื่อนี้มีอยู่ในระบบแล้ว')));
              return;
            }

            // 3.5/6 เช็คประวัติการร้องเรียน
            var checkRep = await database.rawQuery("SELECT COUNT(*) as c FROM incident_report WHERE station_id = ${stat['station_id']}");
            int repCount = checkRep[0]['c'] as int;
            
            if (repCount > 0) {
              Navigator.pop(ctx); // ปิด popup แก้ไขก่อน
              // เปิด popup ยืนยัน
              showDialog(context: context, builder: (ctx2) => AlertDialog(
                title: const Text('Warning'),
                content: Text('หน่วยนี้มีประวัติร้องเรียน $repCount เรื่อง ยืนยันการแก้ไขข้อมูลหรือไม่?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx2), child: const Text('No')),
                  TextButton(onPressed: () async {
                    await database.update('polling_station', {'station_name': newName}, where: 'station_id = ?', whereArgs: [stat['station_id']]);
                    Navigator.pop(ctx2);
                    loadData(); // 3.8 Refreshสดๆเลย ผ่าน
                  }, child: const Text('Yes')),
                ],
              ));
            } else {
               // .6บันทึกเลยถ้าไม่มีประวัติ ผ่านผ่านผ่าน
               await database.update('polling_station', {'station_name': newName}, where: 'station_id = ?', whereArgs: [stat['station_id']]);
               Navigator.pop(ctx);
               loadData();
            }
          }, child: const Text('Save')),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Stations')),
      body: ListView.builder(
        itemCount: stations.length,
        itemBuilder: (c, i) => ListTile(
          title: Text(stations[i]['station_name']),
          trailing: const Icon(Icons.edit),
          onTap: () => editDialog(stations[i]),
        ),
      ),
    );
  }
}

