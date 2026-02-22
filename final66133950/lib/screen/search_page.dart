import 'package:flutter/material.dart';
import '../helpers/db.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  var searchCtrl = TextEditingController();
  String selectedSev = 'All';
  List<Map<String, dynamic>> results = [];

  Future doSearch() async {
    String txt = searchCtrl.text;
    var database = await DB.db;
    
    // 5.5 JOIN และกรองข้อมูล (5.2, 5.3, 5.7)
    String q = '''
      SELECT r.*, p.station_name, v.type_name, v.severity
      FROM incident_report r
      JOIN polling_station p ON r.station_id = p.station_id
      JOIN violation_type v ON r.type_id = v.type_id
      WHERE (r.reporter_name LIKE '%$txt%' OR r.description LIKE '%$txt%')
    ''';

    if (selectedSev != 'All') {
      q += " AND v.severity = '$selectedSev'";
    }

    results = await database.rawQuery(q);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search & Filter')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(controller: searchCtrl, decoration: const InputDecoration(hintText: 'Search Name or Desc...'))),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: selectedSev,
                  items: ['All', 'High', 'Medium', 'Low'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => selectedSev = v!),
                ),
                IconButton(icon: const Icon(Icons.search), onPressed: doSearch),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty 
              ? const Center(child: Text('No records found')) // 5.8
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (c, i) => ListTile(
                    title: Text('${results[i]['type_name']} (${results[i]['severity']})'),
                    subtitle: Text('${results[i]['reporter_name']}: ${results[i]['description']}'),
                  ),
                ),
          )
        ],
      ),
    );
  }
}

