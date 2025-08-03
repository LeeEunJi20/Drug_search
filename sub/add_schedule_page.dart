// ignore_for_file: library_private_types_in_public_api, prefer_final_fields

import 'dart:convert';
import 'package:flutter/material.dart';
//import 'package:path/path.dart';
import 'package:http/http.dart' as http;
class AddSchedulePage extends StatefulWidget {
  const AddSchedulePage({super.key});

  @override
  _AddSchedulePageState createState() => _AddSchedulePageState();
}

class _AddSchedulePageState extends State<AddSchedulePage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _hour = TextEditingController();
  final TextEditingController _minute = TextEditingController();
  String _period = 'AM';

  Future<void> register() async {
    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:5001/schedule"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": _name.text,
          "hour": int.tryParse(_hour.text) ?? 0,
          "minute": int.tryParse(_minute.text) ?? 0,
          "period": _period,
        }),
      );

      //if (!mounted) return;

      if (response.statusCode == 200) {
        print('미쳤니?');
        final addedSchedule = jsonDecode(response.body);
        Navigator.pop(context, addedSchedule);
      } else {
        _showErrorDialog("일정 등록에 실패했습니다: ${response.body}");
      }
    } catch (e) {
      _showErrorDialog("일정을 등록하는 동안 오류가 발생했습니다: $e");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context as BuildContext,
      builder: (context) => AlertDialog(
        title: const Text("오류"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('스케줄 추가')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          /*children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: '의약품 이름',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: _hour,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '시간 (Hour)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: TextField(
                    controller: _minute,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '분 (Minute)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: _period,
              items: ['AM', 'PM']
                  .map((period) => DropdownMenuItem(
                        value: period,
                        child: Text(period),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _period = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: register,
              child: const Text("일정 추가"),
            ),
          ],*/
          children: [
              // 의약품 이름 입력 필드
              _buildInputField(
                controller: _name,
                label: '의약품 이름',
                hint: '예: 아스피린',
                keyboardType: TextInputType.text,
                icon: Icons.medical_services,
              ),
              const SizedBox(height: 16),

              // 시간 및 분 입력 필드
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      controller: _hour,
                      label: '시간 (Hour)',
                      hint: '0-23',
                      keyboardType: TextInputType.number,
                      icon: Icons.access_time,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInputField(
                      controller: _minute,
                      label: '분 (Minute)',
                      hint: '0-59',
                      keyboardType: TextInputType.number,
                      icon: Icons.access_time,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // AM/PM 선택 드롭다운
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 3,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DropdownButton<String>(
                  value: _period,
                  isExpanded: true,
                  items: ['AM', 'PM']
                      .map((period) => DropdownMenuItem(
                            value: period,
                            child: Text(
                              period,
                              style: TextStyle(fontSize: 16),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _period = value!;
                    });
                  },
                  underline: const SizedBox(), // 기본 밑줄 없애기
                ),
              ),
              const SizedBox(height: 24),

              // 고급스러운 일정 추가 버튼
              GestureDetector(
                onTap: register,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 216, 240, 233), // 단색 배경

                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "일정 추가",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 51, 66, 66),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
        ),
      ),
    );
  }

  // 공통된 스타일의 입력 필드
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required TextInputType keyboardType,
    required IconData icon,

  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]), // 힌트 텍스트 색상
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 174, 223, 206)), // 아이콘 색상
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }
}
