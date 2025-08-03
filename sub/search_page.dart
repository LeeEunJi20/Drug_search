import 'package:flutter/material.dart';
import 'detail_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _entpNameController = TextEditingController();
  List<dynamic>? _drugDataList;

  Future<void> fetchDrugData({String? itemName, String? entpName}) async {
    final queryParameters = <String, String>{};

    if (itemName != null && itemName.isNotEmpty)
      queryParameters['itemName'] = itemName;
    if (entpName != null && entpName.isNotEmpty)
      queryParameters['entpName'] = entpName;

    final uri = Uri.http('10.0.2.2:5001', '/get_drug_info', queryParameters);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _drugDataList = data['body']['items'];
      });
    } else {
      setState(() {
        _drugDataList = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('약품 정보를 가져오지 못했습니다. 다시 시도해주세요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Color.fromARGB(255, 216, 240, 233); // 배경 색상 설정

    return Scaffold(
      appBar: AppBar(
        title: const Text('약품이름과 업체명으로 검색'),
        backgroundColor: backgroundColor, // 앱바 색상
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _itemNameController,
              decoration: InputDecoration(
                labelText: '약품 이름을 입력하세요',
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 197, 197, 197), // 라벨 색상
                  fontWeight: FontWeight.w600,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: backgroundColor), // 테두리 색상
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: backgroundColor, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _entpNameController,
              decoration: InputDecoration(
                labelText: '업체명을 입력하세요',
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 197, 197, 197), // 라벨 색상
                  fontWeight: FontWeight.w600,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: backgroundColor), // 테두리 색상
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: backgroundColor, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () {
                fetchDrugData(
                  itemName: _itemNameController.text,
                  entpName: _entpNameController.text,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: backgroundColor, // 버튼 색상
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: const Text(
                '검색',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 15.0),
            if (_drugDataList != null)
              Expanded(
                child: ListView.builder(
                  itemCount: _drugDataList!.length,
                  itemBuilder: (context, index) {
                    final drugData = _drugDataList![index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: const Color.fromARGB(255, 247, 247, 247), // 박스 색상을 여기서 설정
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        title: Text(
                          drugData['itemName'] ?? '약품명 없음',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color.fromARGB(255, 117, 117, 117), // 항목 제목 색상
                          ),
                        ),
                        subtitle: Text(
                          drugData['entpName'] ?? '업체명 없음',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailPage(drugData: drugData),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            if (_drugDataList == null)
              Center(
                child: Text(
                  '검색 결과가 없습니다.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
