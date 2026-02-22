import 'package:flutter/material.dart';
//import 'package:firebase_core/firebase_core.dart';
import 'helpers/db.dart';
import 'screen/report_page.dart';
import 'screen/edit_station_page.dart';
import 'screen/incident_list_page.dart';
import 'screen/search_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await Firebase.initializeApp(); ไม่ผ่าน
  runApp(const MaterialApp(home: HomePage(), debugShowCheckedModeBanner: false));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int totalReports = 0;
  List<Map<String, dynamic>> topStations = [];

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future loadStats() async {
    final database = await DB.db; // 1.3 & 1.4 สร้าง/เช็คไฟล์เลย
    // 1.6 นับทั้งหมด ผ่าน
    var countRes = await database.rawQuery('SELECT COUNT(*) as c FROM incident_report');
    totalReports = countRes[0]['c'] as int;

    // 1.7 3ที่ ที่มากสุด ผ่าน
    topStations = await database.rawQuery('''
      SELECT p.station_name, COUNT(r.report_id) as cnt
      FROM polling_station p
      LEFT JOIN incident_report r ON p.station_id = r.station_id
      GROUP BY p.station_id
      ORDER BY cnt DESC
      LIMIT 3
    ''');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Total Reports: $totalReports', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            const Text('Top 3 Stations:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...topStations.map((s) => Text('${s['station_name']} - ${s['cnt']} reports')).toList(),
            const SizedBox(height: 40),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportPage())).then((_) => loadStats()), child: const Text('1. Report Incident')),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditStationPage())).then((_) => loadStats()), child: const Text('2. Edit Polling Station')),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IncidentListPage())).then((_) => loadStats()), child: const Text('3. Incident List')),
            ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPage())), child: const Text('4. Search & Filter')),
          ],
        ),
      ),
    );
  }
}
