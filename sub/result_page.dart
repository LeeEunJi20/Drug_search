import 'package:flutter/material.dart';

// ResultPage 클래스: 검색 결과 페이지
class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('결과 페이지'), // 결과 페이지 제목
      ),
      body: const Center(
        child: Text(
          '결과페이지',
          style: TextStyle(fontSize: 24), // 텍스트 스타일 설정
        ),
      ),
    );
  }
}
