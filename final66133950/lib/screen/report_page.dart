import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../helpers/db.dart ';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  var nameCtrl = TextEditingController();
  var descCtrl = TextEditingController();
  File? imgFile;
  List<Map<String, dynamic>> stations = [];
  List<Map<String, dynamic>> types = [];
  int? statId;
  int? typeId;

  @override
  void initState() {
    super.initState();
    loadDropdowns();
  }

  Future loadDropdowns() async {
    var database = await DB.db;
    stations = await database.query('polling_station');
    types = await database.query('violation_type');
    setState(() {});
  }

  Future pickPic() async {
    final p = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (p != null) setState(() => imgFile = File(p.path));
  }

  Future saveToDB() async {
    if (statId == null || typeId == null) return;
    
    // 2.6 แบบไม่มีเน็ต ผ่าน
    var database = await DB.db;
    await database.insert('incident_report', {
      'station_id': statId,
      'type_id': typeId,
      'reporter_name': nameCtrl.text,
      'description': descCtrl.text,
      'evidence_photo': imgFile?.path ?? '',
      'timestamp': DateTime.now().toString(),
    });

    // 2.7/8 Firebase ไม่น่ารอด
    try {
      String photoForOnline = "null";
      if (imgFile != null) {
        //2.8 ไม่น่า ได้แต่offline เพราะไม่ขึ้นfirebase
        photoForOnline = imgFile!.path.startsWith('http') ? imgFile!.path : "OFFLINE_ONLY";
      }

      await FirebaseFirestore.instance.collection('incident_reports').add({
        'station_id': statId,
        'type_id': typeId,
        'reporter_name': nameCtrl.text,
        'description': descCtrl.text,
        'evidence_photo': photoForOnline,
        'timestamp': DateTime.now().toString(),
      });
    } catch (e) {
      print("Firebase Error (Ignored in offline mode): $e");
    }

    Navigator.pop(context); // 1.2 กลับหน้า Home
  }
  //หน้าจอรับค่า 2.1/2 ผ่าน
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Reporter Name')),
          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
          //2.2
          DropdownButton<int>(
            hint: const Text("Select Station"),
            value: statId,
            items: stations.map((s) => DropdownMenuItem<int>(value: s['station_id'], child: Text(s['station_name']))).toList(),
            onChanged: (v) => setState(() => statId = v),
          ),
          DropdownButton<int>(
            hint: const Text("Select Violation"),
            value: typeId,
            items: types.map((t) => DropdownMenuItem<int>(value: t['type_id'], child: Text(t['type_name']))).toList(),
            onChanged: (v) => setState(() => typeId = v),
          ),
          ElevatedButton(onPressed: pickPic, child: const Text('Pick Image')),
          if (imgFile != null) Image.file(imgFile!, height: 100),
          ElevatedButton(onPressed: saveToDB, child: const Text('Save Report')),
        ],
      ),
    );
  }
}
