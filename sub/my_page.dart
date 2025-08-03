import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gong/main.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'dart:convert'; // JSON 사용을 위한 패키지
import 'package:http/http.dart' as http;

class MyPage extends StatefulWidget {
  const MyPage({super.key});

  @override
  _MyPageState createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  bool isLoggedIn = false;
  String username = ""; // 로그인한 사용자 이름
  Map<String, dynamic> profileData = {
    "name": "없음",
    "email": "없음",
    "conditions": "없음",
    "allergies": "없음",
    "medications": "없음"
  }; // 프로필 데이터를 저장할 변수들

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // 로그인 상태 확인
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
      username = prefs.getString("username") ?? ""; // 사용자 이름 불러오기
      profileData["name"] = prefs.getString("name") ?? "없음";
      profileData["email"] = prefs.getString("email") ?? "없음";
    });

    if (isLoggedIn) {
      await fetchProfile(); // 로그인 상태일 경우 프로필 정보 불러오기
    }
  }

  // 프로필 정보를 서버에서 불러오는 함수
  Future<void> fetchProfile() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:5001/profile/$username'));

      if (response.statusCode == 200) {
        setState(() {
          profileData = jsonDecode(response.body);
        });
      } else {
        print("Failed to fetch profile: ${response.body}");
      }
    } catch (e) {
      print("Error fetching profile: $e");
    }
  }

  // 로그아웃 함수
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isLoggedIn", false); // 로그인 상태 해제
    await prefs.remove("username"); // 사용자 이름 정보 제거
    setState(() {
      isLoggedIn = false;
      username = "";
      profileData = {
        "name": "없음",
        "email": "없음",
        "conditions": "없음",
        "allergies": "없음",
        "medications": "없음"
      };
    });
    // 메인 화면으로 돌아가기
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
      (route) => false, // 모든 이전 화면을 제거
    );
  }

  void _navigateToEditProfile(String field, String currentValue) async {
    final updatedValue = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(field: field, currentValue: currentValue, username: username),
      ),
    );

    if (updatedValue != null) {
      setState(() {
        profileData[field] = updatedValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("마이페이지"),
        actions: isLoggedIn
            ? [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    _logout();
                  },
                ),
              ]
            : null,
      ),
      body: Center(
        child: isLoggedIn
            ? ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildProfileField("이름", "name"),
                  _buildProfileField("이메일", "email"),
                  _buildProfileField("기저질환", "conditions"),
                  _buildProfileField("알레르기", "allergies"),
                  _buildProfileField("복용약", "medications"),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
                      ).then((_) => _checkLoginStatus()); // 로그인 후 상태 확인
                    },
                    child: const Text("로그인"),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SignupPage()),
                      );
                    },
                    child: const Text("회원가입"),
                  ),
                ],
              ),
      ),
    );
  }

  // 프로필 필드를 표시하는 함수
  Widget _buildProfileField(String label, String fieldKey) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(profileData[fieldKey] ?? "없음"),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {
            _navigateToEditProfile(fieldKey, profileData[fieldKey] ?? "");
          },
        ),
      ),
    );
  }
}

// 프로필 수정 페이지
class EditProfilePage extends StatefulWidget {
  final String field;
  final String currentValue;
  final String username;

  const EditProfilePage({
    required this.field,
    required this.currentValue,
    required this.username,
    Key? key,
  }) : super(key: key);

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
  }

  Future<void> _save() async {
    try {
      final response = await http.patch(
        Uri.parse('http://10.0.2.2:5001/profile/${widget.username}'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({widget.field: _controller.text}),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context, _controller.text);
      } else {
        print("Failed to update profile: ${response.body}");
      }
    } catch (e) {
      print("Error updating profile: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("수정")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(labelText: widget.field),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              child: const Text("저장"),
            ),
          ],
        ),
      ),
    );
  }
}
