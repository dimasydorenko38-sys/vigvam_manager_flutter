import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const VigVamApp());
}

class VigVamApp extends StatelessWidget {
  const VigVamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vigvam Manager PRO',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const MainScheduleScreen(),
    );
  }
}

class MainScheduleScreen extends StatefulWidget {
  const MainScheduleScreen({super.key});

  @override
  State<MainScheduleScreen> createState() => _MainScheduleScreenState();
}

class _MainScheduleScreenState extends State<MainScheduleScreen> {
  final String apiBase = "http://localhost:8082/api";
  Map<String, dynamic>? scheduleData;
  bool isLoading = false;

  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _orgIdController = TextEditingController(text: "2");
  final TextEditingController _startController = TextEditingController(text: "2026-03-05");
  final TextEditingController _endController = TextEditingController(text: "2026-03-14");

  Future<void> fetchSchedule() async {
    setState(() => isLoading = true);
    
    final payload = {
      "startDate": _startController.text,
      "endDate": _endController.text,
      "organizationId": int.tryParse(_orgIdController.text) ?? 2
    };

    try {
      final response = await http.post(
        Uri.parse('$apiBase/schedule/period'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_tokenController.text}',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        setState(() {
          scheduleData = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text("Vigvam Manager PRO", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: fetchSchedule)],
      ),
      body: Column(
        children: [
          _buildTopPanel(),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator())
              : scheduleData == null 
                ? const Center(child: Text("Введіть токен та оновіть"))
                : _buildMainContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF1E293B),
      child: Column(
        children: [
          TextField(
            controller: _tokenController,
            obscureText: true,
            style: const TextStyle(color: Colors.white, fontSize: 11),
            decoration: const InputDecoration(labelText: "JWT Token", labelStyle: TextStyle(color: Colors.indigoAccent), isDense: true),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildSmallField(_startController, "Start")),
              const SizedBox(width: 4),
              Expanded(child: _buildSmallField(_endController, "End")),
              const SizedBox(width: 4),
              ElevatedButton(onPressed: fetchSchedule, child: const Text("OK")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontSize: 11),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.white70), isDense: true),
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(alignment: Alignment.centerLeft, child: Text("👤 ІНДИВІДУАЛЬНІ ЗАНЯТТЯ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
          ),
          _buildGrid("INDIVIDUAL"),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(alignment: Alignment.centerLeft, child: Text("👥 ГРУПОВІ ЗАНЯТТЯ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
          ),
          _buildGrid("GROUP"),
        ],
      ),
    );
  }

  Widget _buildGrid(String type) {
    final schedule = scheduleData!['schedule'] as Map<String, dynamic>;
    final employees = scheduleData!['employeesData'] as List<dynamic>;
    final dates = schedule.keys.toList()..sort();
    final settings = scheduleData!['organization']['settingLessons'][type];

    if (settings == null) return const SizedBox();

    return Container(
      height: 500, // Фіксована висота для скролу
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: _buildTable(dates, schedule, employees, settings, type),
          ),
        ),
      ),
    );
  }

  Widget _buildTable(List<String> dates, Map schedule, List emps, Map settings, String type) {
    final int step = settings['lessonDurationMinutes'] + settings['breakDurationMinutes'];
    final startWork = settings['firstHourOfWork'].toString().substring(0, 5);
    final endWork = settings['lastHourOfWork'].toString().substring(0, 5);

    List<Widget> columns = [];

    // 1. Колонка з часом (Sticky)
    columns.add(_buildTimeColumn(startWork, endWork, step));

    // 2. Колонки для кожної дати та викладача
    for (var date in dates) {
      final dayData = schedule[date];
      final List empIds = dayData['employeeIds'] ?? [];
      
      for (var id in empIds) {
        final emp = emps.firstWhere((e) => e['id'] == id, orElse: () => {'name': 'ID: $id'});
        columns.add(_buildEmployeeColumn(date, emp, dayData, startWork, endWork, step, type));
      }
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: columns);
  }

  Widget _buildTimeColumn(String start, String end, int step) {
    List<Widget> cells = [
      Container(height: 60, width: 60, color: const Color(0xFF0F172A), child: const Center(child: Icon(Icons.access_time, color: Colors.white, size: 16)))
    ];
    
    var current = _parseTime(start);
    var endTime = _parseTime(end);

    while (current.isBefore(endTime) || current.isAtSameMomentAs(endTime)) {
      cells.add(Container(
        height: 100, width: 60,
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200)),
        child: Center(child: Text(_formatTime(current), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 10))),
      ));
      current = current.add(Duration(minutes: step));
    }
    return Column(children: cells);
  }

  Widget _buildEmployeeColumn(String date, Map emp, Map dayData, String start, String end, int step, String type) {
    List<Widget> cells = [
      Container(
        height: 60, width: 180,
        padding: const EdgeInsets.all(4),
        color: const Color(0xFFF1F5F9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(date.split('-').reversed.join('.'), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
            Text(emp['name'], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 2),
          ],
        ),
      )
    ];

    var current = _parseTime(start);
    var endTime = _parseTime(end);

    while (current.isBefore(endTime) || current.isAtSameMomentAs(endTime)) {
      final tStr = _formatTime(current);
      
      // Логіка пошуку занять
      final List lessons = dayData['lessons'] ?? [];
      final List plans = dayData['planningLessons'] ?? [];
      final List conflicts = dayData['conflictList'] ?? [];

      final currentLessons = lessons.where((l) => (l['lessonType'] ?? l['type']) == type && l['employeeId'] == emp['id'] && l['lessonDateTime'].toString().contains(tStr)).toList();
      final currentPlans = plans.where((p) => p['lessonType'] == type && p['employeeId'] == emp['id'] && p['lessonTime'].toString().contains(tStr)).toList();
      final hasConflict = conflicts.any((c) => c['lessonType'] == type && c['employeeId'] == emp['id'] && c['startTime'].toString().contains(tStr));

      cells.add(Container(
        height: 100, width: 180,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade100)),
        child: Stack(
          children: [
            if (currentLessons.isEmpty && currentPlans.isEmpty) const Align(alignment: Alignment.topRight, child: Icon(Icons.add, size: 12, color: Colors.indigo)),
            Column(
              children: [
                ...currentPlans.map((p) => _buildLessonCard(p, true, false)),
                ...currentLessons.map((l) => _buildLessonCard(l, false, hasConflict)),
              ],
            ),
          ],
        ),
      ));
      current = current.add(Duration(minutes: step));
    }
    return Column(children: cells);
  }

  Widget _buildLessonCard(Map item, bool isPlan, bool hasConflict) {
    final status = item['lessonStatus'] ?? 'NULL';
    Color bgColor = Colors.blue.shade50;
    Color borderColor = Colors.blue.shade200;
    String icon = "🔘";
if (status == 'WAIT') { 
      bgColor = Colors.lightBlue.shade50; 
      borderColor = Colors.lightBlue.shade300; 
      icon = "⏳"; 
    }
    if (status == 'DONE') { 
      bgColor = Colors.green.shade50; 
      borderColor = Colors.green.shade400; 
      icon = "✅"; 
    }
    if (status == 'CANCELED') { 
      bgColor = Colors.red.shade50; 
      borderColor = Colors.red.shade400; 
      icon = "❌"; 
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isPlan ? Colors.grey.shade100 : bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isPlan ? Colors.grey.shade300 : borderColor, width: 1, style: isPlan ? BorderStyle.none : BorderStyle.solid),
        boxShadow: [if (!isPlan) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2)],
      ),
      child: Stack(
        children: [
          if (hasConflict) const Positioned(right: 0, bottom: 0, child: Text("🚨", style: TextStyle(fontSize: 14))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("👶 Дитина: ${item['childId'] ?? '---'}", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(item['comments'] ?? '', style: const TextStyle(fontSize: 7, fontStyle: FontStyle.italic), maxLines: 1, overflow: TextOverflow.ellipsis),
              const Divider(height: 8, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("$icon $status", style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                  Text("Srv: ${item['serviceTypeId']}", style: const TextStyle(fontSize: 7, color: Colors.grey)),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final org = scheduleData?['organization'];
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16), color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(org?['organizationName']?.toUpperCase() ?? "VIGVAM", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text("📍 ${org?['organizationCity']} • ID: ${org?['id']}", style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  DateTime _parseTime(String t) => DateTime.parse("2026-01-01 $t:00");
  String _formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);
}