import 'package:flutter/material.dart';
import 'package:gong/sub/my_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  // 로그인 요청 함수
  Future<void> login() async {
    final response = await http.post(
      Uri.parse("http://10.0.2.2:5001/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": _username.text,
        "password": _password.text,
      }),
    );
    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("isLoggedIn", true); // 로그인 상태 저장
      await prefs.setString("username", data["username"]);
      await prefs.setString("name", data["name"]);
      await prefs.setString("email", data["email"]);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("로그인 성공"),
          content: const Text("로그인에 성공했습니다."),
          actions: [
            TextButton(
              onPressed: () {
                // 명시적으로 MyPage로 이동
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const MyPage()),
                );
              },
              child: const Text("확인"),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("오류"),
          content: const Text("로그인에 실패했습니다."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("확인"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("로그인")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 타이틀
              const Text(
                "로그인",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 146, 161, 157), // 타이틀 색상
                ),
              ),
              const SizedBox(height: 40),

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
              const SizedBox(height: 24),

              // 고급스러운 로그인 버튼
              GestureDetector(
                onTap: login,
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
                      "로그인",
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

              const SizedBox(height: 24),

              // 회원가입 버튼
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignupPage()),
                  );
                },
                child: const Text(
                  "계정이 없으신가요? 회원가입",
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
            blurRadius:3,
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
