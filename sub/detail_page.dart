import 'package:flutter/material.dart';

class DetailPage extends StatelessWidget {
  final Map<String, dynamic>? drugData;

  const DetailPage({super.key, required this.drugData});

  @override
  Widget build(BuildContext context) {
    if (drugData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('상세 정보')),
        body: const Center(child: Text('데이터가 없습니다.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(drugData!['itemName'] ?? '약품 상세 정보')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('약품 이름: ${drugData!['itemName'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8.0),
            Text('제조업체: ${drugData!['entpName'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8.0),
            Text('효능: ${drugData!['efcyQesitm'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8.0),
            Text('사용법: ${drugData!['useMethodQesitm'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8.0),
            Text('주의사항: ${drugData!['atpnnQesitm'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8.0),
            Text('부작용: ${drugData!['seQesitm'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8.0),
            Text('보관법: ${drugData!['depositMethodQesitm'] ?? '정보 없음'}',
                style: const TextStyle(fontSize: 16)),
            // 더 많은 세부 정보를 표시하려면 이곳에 추가하세요.
          ],
        ),
      ),
    );
  }
}
