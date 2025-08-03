import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _id = TextEditingController();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _password2 = TextEditingController();
  final TextEditingController _email = TextEditingController();

  // 회원가입 요청 함수
  Future<void> register() async {
    // 이메일에 '@' 포함 및 비밀번호 일치 여부 확인
    if (_email.text.contains("@") && _password.text == _password2.text) {
      try {
        final response = await http.post(
          Uri.parse("http://10.0.2.2:5001/signup"), // 서버 URL
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "id": _id.text,
            "username": _username.text,
            "password": _password.text,
            "name": _username.text,
            "email": _email.text,
          }),
        );

        if (response.statusCode == 200) {
          // 회원가입 성공 시 SharedPreferences에 정보 저장
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("username", _username.text);
          await prefs.setString("name", _username.text); // 이름 저장
          await prefs.setString("email", _email.text);

          // 회원가입 성공 팝업창
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("회원가입 성공"),
              content: const Text("회원가입이 완료되었습니다."),
              actions: [
                TextButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus(); // 입력 필드 포커스 해제
                    Navigator.pop(context); // 팝업창 닫기
                    Navigator.pop(context); // 로그인 페이지로 돌아가기
                  },
                  child: const Text("확인"),
                ),
              ],
            ),
          );
        } else {
          // 서버 응답 에러 처리
          _showErrorDialog("회원가입 실패: ${response.body}");
        }
      } catch (e) {
        // 네트워크 오류 처리
        _showErrorDialog("네트워크 오류가 발생했습니다.");
      }
    } else {
      // 입력값 유효성 검사 실패 시 처리
      _showErrorDialog("잘못된 입력이거나 비밀번호가 일치하지 않습니다.");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("오류"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("회원가입")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 타이틀
              const Text(
                "회원가입",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 146, 161, 157), // 타이틀 색상
                ),
              ),
              const SizedBox(height: 40),

              // ID 입력 필드
              _buildInputField(
                controller: _id,
                label: "ID",
                icon: Icons.account_circle_outlined,
                obscureText: false,
              ),
              const SizedBox(height: 16),

              // 회원 이름 입력 필드
              _buildInputField(
                controller: _username,
                label: "회원 이름",
                icon: Icons.person_outline,
                obscureText: false,
              ),
              const SizedBox(height: 16),

              // 비밀번호 입력 필드
              _buildInputField(
                controller: _password,
                label: "비밀번호",
                icon: Icons.lock_outline,
                obscureText: true,
              ),
              const SizedBox(height: 16),

              // 비밀번호 확인 입력 필드
              _buildInputField(
                controller: _password2,
                label: "비밀번호 확인",
                icon: Icons.lock_outline,
                obscureText: true,
              ),
              const SizedBox(height: 16),

              // 이메일 입력 필드
              _buildInputField(
                controller: _email,
                label: "이메일",
                icon: Icons.email_outlined,
                obscureText: false,
              ),
              const SizedBox(height: 24),

              // 고급스러운 회원가입 버튼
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
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      "회원가입",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 51, 66, 66), // 글자 색상
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 로그인 페이지로 돌아가는 링크
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // 로그인 페이지로 돌아가기
                },
                child: const Text(
                  "이미 계정이 있으신가요? 로그인",
                  style: TextStyle(
                    color: Color.fromARGB(255, 106, 117, 114), // 글자 색상
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 공통된 스타일의 입력 필드
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool obscureText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Color.fromARGB(255, 106, 117, 114), // 라벨 색상
          ),
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 106, 117, 114)), // 아이콘 색상
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: const Color.fromARGB(255, 243, 243, 243),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
      ),
    );
  }
}
