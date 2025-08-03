/*import 'package:flutter/material.dart';
import 'result_page.dart'; // ResultPage import

// AiSearchPage 클래스: AI 검색 화면
class AiSearchPage extends StatelessWidget {
  const AiSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: IconButton(
            icon: const Icon(Icons.check), // 결과 페이지로 이동
            onPressed: () {
              // 아이콘 클릭 시 ResultPage로 이동
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ResultPage()),
              );
            },
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Ai검색',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AiSearchPage extends StatefulWidget {
  const AiSearchPage({super.key});

  @override
  _AiSearchPageState createState() => _AiSearchPageState();
}

class _AiSearchPageState extends State<AiSearchPage> {
  final Map<String, bool> shapeSelections = {
    '전체': false,
    '원형': false,
    '타원형': false,
    '반원형': false,
    '삼각형': false,
    '사각형': false,
    '마름모': false,
    '장방형': false,
    '오각형': false,
    '육각형': false,
    '팔각형': false,
    '기타': false,
  };

  final Map<String, bool> colorSelections = {
    '전체': false,
    '하양': false,
    '노랑': false,
    '주황': false,
    '분홍': false,
    '빨강': false,
    '갈색': false,
    '연두': false,
    '초록': false,
  };

  final Map<String, bool> formulationSelections = {
    '전체': false,
    '정제': false,
    '경질캡슐': false,
    '연질캡슐': false,
  };

  void searchImages() async {
    var shapes = shapeSelections.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    var colors = colorSelections.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    var formulations = formulationSelections.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    var response = await http.post(
      Uri.parse('http://10.0.2.2:5001/search_images'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'shapes': shapes,
        'colors': colors,
        'formulations': formulations,
      }),
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      print('서버 응답 데이터: $data');

      if (data['similar_images'] is List) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImageResultsPage(images: data['similar_images']),
          ),
        );
      } else {
        showNoResultsDialog();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("이미지를 불러오는데 실패했습니다.")),
      );
    }
  }

  void showNoResultsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('결과 없음'),
          content: const Text('선택한 기준에 따른 유사 이미지를 찾을 수 없습니다.'),
          actions: <Widget>[
            TextButton(
              child: const Text('확인'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('특성 선택')),
      body: ListView(
        children: <Widget>[
          buildCheckboxListTile(shapeSelections, '모양 선택'),
          buildCheckboxListTile(colorSelections, '색상 선택'),
          buildCheckboxListTile(formulationSelections, '제형 선택'),
          ElevatedButton(
            onPressed: searchImages,
            child: const Text('검색'),
          ),
        ],
      ),
    );
  }

  Widget buildCheckboxListTile(Map<String, bool> selections, String title) {
    return ExpansionTile(
      title: Text(title),
      children: selections.keys.map((key) {
        return CheckboxListTile(
          title: Text(key),
          value: selections[key],
          onChanged: (bool? value) {
            setState(() {
              selections[key] = value ?? false;
            });
          },
        );
      }).toList(),
    );
  }
}

class ImageResultsPage extends StatelessWidget {
  final List<dynamic> images;

  const ImageResultsPage({required this.images, super.key});

  Future<void> showMedicineInfo(
      BuildContext context, Map<String, dynamic> medicineInfo) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('의약품 정보'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('이름: ${medicineInfo['itemName'] ?? '정보 없음'}'),
                Text('효능: ${medicineInfo['efcyQesitm'] ?? '정보 없음'}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('닫기'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('이미지 결과')),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: 0.75, // 가로:세로 비율 조정
        ),
        padding: const EdgeInsets.all(8.0),
        itemCount: images.length,
        itemBuilder: (context, index) {
          final imageData = images[index] as Map<String, dynamic>;
          final imageName = imageData['image'] as String;
          final medicineInfo = imageData['medicine_info'] as Map<String, dynamic>;

          return InkWell(
            onTap: () => showMedicineInfo(context, medicineInfo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.network(
                    'http://10.0.2.2:5001/images/$imageName',
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    imageName,
                    style: const TextStyle(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
