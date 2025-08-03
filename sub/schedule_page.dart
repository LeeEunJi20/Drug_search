import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gong/sub/add_schedule_page.dart';
import 'package:http/http.dart' as http;

class SchedulePage extends StatefulWidget {
  const SchedulePage({Key? key}) : super(key: key);

  @override
  _SchedulePageState createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  List<Map<String, dynamic>> scheduleList = [];

  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  Future<void> fetchSchedules() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:5001/schedule'));

      if (response.statusCode == 200) {
        setState(() {
          scheduleList = List<Map<String, dynamic>>.from(jsonDecode(response.body)['schedules']);
        });
      } else {
        print("Failed to fetch schedules: ${response.body}");
      }
    } catch (e) {
      print("Error fetching schedules: $e");
    }
  }

  Future<void> toggleCompleted(int id, bool completed) async {
    try {
      final response = await http.patch(
        Uri.parse('http://10.0.2.2:5001/schedule/$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"completed": completed}),
      );

      if (response.statusCode == 200) {
        setState(() {
          final schedule = scheduleList.firstWhere((element) => element['id'] == id);
          schedule['completed'] = completed;
        });
      } else {
        print("Failed to update schedule: ${response.body}");
      }
    } catch (e) {
      print("Error updating schedule: $e");
    }
  }

  Future<void> deleteSchedule(int id) async {
    try {
      final response = await http.delete(Uri.parse('http://10.0.2.2:5001/schedule/$id'));

      if (response.statusCode == 200) {
        setState(() {
          scheduleList.removeWhere((element) => element['id'] == id);
        });
      } else {
        print("Failed to delete schedule: ${response.body}");
      }
    } catch (e) {
      print("Error deleting schedule: $e");
    }
  }

  void _navigateToAddSchedulePage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddSchedulePage()),
    );

    if (result != null) {
      setState(() {
        scheduleList.add(result); // 추가된 스케줄 반영
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('스케줄 목록')),
      body: ListView.builder(
        itemCount: scheduleList.length,
        itemBuilder: (context, index) {
          final schedule = scheduleList[index];
          return ListTile(
            leading: Checkbox(
              value: schedule['completed'],
              onChanged: (value) {
                toggleCompleted(schedule['id'], value ?? false);
              },
            ),
            title: Text(schedule['name']),
            subtitle: Text(
              "${schedule['hour'].toString().padLeft(2, '0')}:${schedule['minute'].toString().padLeft(2, '0')} ${schedule['period']}",
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                deleteSchedule(schedule['id']);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddSchedulePage,
        child: const Icon(Icons.add),
      ),
    );
  }
}
