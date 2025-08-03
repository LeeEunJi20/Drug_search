import 'package:flutter/material.dart';
import 'sub/home_page.dart'; //홈
import 'sub/my_page.dart'; //마이페이지
import 'sub/search_page.dart'; //검색
import 'sub/ai_search_page.dart'; //ai검색
import 'sub/schedule_page.dart'; //스케줄
//login import
//signup import

//아이콘 사이트 -> https://www.fluttericon.com/
PageController pageController = PageController();

void main() {
  runApp(const MyApp()); // MyApp호출
}

// MyApp class
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      /*// MaterialApp: 구조와 테마 설정
      title: 'Flutter App with Navigation',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),*/
      theme: ThemeData(
        primarySwatch: Colors.blue,  // 기본 색상 테마 설정
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color.fromARGB(255, 89, 117, 117)),  // 텍스트 색상 설정
        ),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: Color.fromARGB(255, 89, 117, 117)),  // 텍스트 필드 라벨 색상
        ),
        buttonTheme: const ButtonThemeData(
          buttonColor: Color.fromARGB(255, 216, 240, 233),  // 버튼 배경색 설정
        ),
        elevatedButtonTheme: const ElevatedButtonThemeData(
          style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Color.fromARGB(255, 216, 240, 233),), // 버튼 배경색
              foregroundColor: WidgetStatePropertyAll(Color.fromARGB(255, 89, 117, 117)), // 버튼 텍스트 색상
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 16.0, horizontal: 32.0)), // 버튼 패딩
              shape: WidgetStatePropertyAll(RoundedRectangleBorder( // 버튼 모서리 둥글게
                borderRadius: BorderRadius.all(Radius.circular(12.0)),
              )),
          ),       
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 216, 240, 233),  // 배경색
          foregroundColor: Color.fromARGB(255, 59, 78, 78),  // 아이콘 및 타이틀 색상
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color.fromARGB(255, 216, 240, 233),  // 배경색
          foregroundColor: Color.fromARGB(255, 137, 180, 180)  // 아이콘 및 타이틀 색상
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color.fromARGB(255, 216, 240, 233),  // 배경색
          selectedItemColor: Color.fromARGB(255, 69, 102, 92),  // 선택된 아이템 아이콘 색상
          unselectedItemColor: Color.fromARGB(255, 137, 180, 180),  // 선택되지 않은 아이템 아이콘 색상
        ),
        iconTheme: const IconThemeData(
          color: Color.fromARGB(255, 137, 180, 180)
        ),
        scaffoldBackgroundColor: 
        const Color.fromARGB(255, 255, 255, 255),
        
      ),
      home: const MainScreen(), // 앱의 첫 번째 화면
    );
  }
}

// MainScreen: 상태 저장을 위한 Stateful 위젯
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState(); // MainScreenState 초기화
}

// MainScreen의 상태 관리 클래스
class _MainScreenState extends State<MainScreen> {
  int _index = 0; // 현재 페이지 번호를 저장하는 변수
  static const List<Widget> _pages = <Widget>[
    // _pages: 페이지 인덱스를 이용해 화면 간 전환을 쉽게 함
    HomePage(),
    SchedulePage(), // SchedulePage 두 번째 위치
    MyPage(), // MyPage 세 번째 위치
  ];

  // 페이지 선택 시 호출되는 함수
  void _onItemTapped(int index) {
    // 선택한 index로 업데이트
    setState(() {
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: GestureDetector(
            onTap: () {
              // 검색 화면으로 이동
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchPage()),
              );
            },
            child: Container(
              height: 40.0,  // 버튼 높이 설정
              padding: const EdgeInsets.only(left: 16.0, right: 10.0),  // 텍스트와 아이콘 간 간격 설정
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),  // 배경색 설정
                borderRadius: BorderRadius.circular(25.0), // 타원형 모서리 설정
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,  // 아이콘을 오른쪽 정렬
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // 검색 화면으로 이동
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchPage()),
                        );
                      },
                      child: const Text(
                        '검색어를 입력하세요',  // 힌트 텍스트
                        style: TextStyle(
                          color: Color.fromARGB(255, 89, 117, 117),  // 텍스트 색상
                          fontSize: 16.0, // 폰트 크기
                        ),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.search,
                    color: Color.fromARGB(255, 59, 78, 78), // 아이콘 색상
                    size: 28.0, // 아이콘 크기 설정
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      /*body: Stack(
        children: [
          // HomePage일 때만 AiSearchPage 버튼을 화면 중앙에 표시
          if (_index == 0)
            Center(
              child: IconButton(
                icon: const Icon(Icons.person_off, size: 50),
                onPressed: () {
                  // AI 검색 화면으로 이동
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AiSearchPage()),
                  );
                },
              ),
            ),
          _pages[_index], // _index에 따라 해당 페이지를 표시
        ],
      ),*/
      body: Stack(
        children: [
          // HomePage일 때만 AiSearchPage 버튼을 화면 중앙에 표시
          if (_index == 0)
            Column(
              mainAxisAlignment: MainAxisAlignment.start,  // 아이템 간 공간을 고르게 분배
              children: <Widget>[
                
                const Padding(
                  padding: EdgeInsets.only(top: 20.0, left: 20.0, bottom: 10), // 상단에 여백 추가
                  child: Align(
                    alignment: Alignment.centerLeft,  // 텍스트를 왼쪽으로 정렬
                    child: Text(
                      '의약품을 쉽게 검색해보세요!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 113, 124, 121), // 타이틀 색상
                      ),
                      overflow: TextOverflow.ellipsis,  // 텍스트가 넘칠 경우 ... 처리
                    ),
                  ),
                ),
                const SizedBox(height: 10), // 텍스트와 버튼 사이 간격을 20으로 설정

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 의약품 찾기 버튼 (왼쪽)
                    GestureDetector(
                      onTap: () {
                        // 검색 페이지로 이동
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchPage()),
                        );
                      },
                      child: Container(
                        width: 180,
                        padding: const EdgeInsets.symmetric(vertical:80),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 248, 248, 248),
                          borderRadius: BorderRadius.circular(30), // 둥근 사각형 모양
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(255, 110, 110, 110).withOpacity(0.5),
                              spreadRadius: 0,
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Column(  // 아이콘과 텍스트 세로로 배치
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.medication_outlined, 
                              size: 100,
                              color: Color.fromARGB(255, 96, 139, 128),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "이름/업체명 검색",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 96, 139, 128),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    // 모양 버튼 (오른쪽)
                    GestureDetector(
                      onTap: () {
                        // AI 검색 페이지로 이동
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AiSearchPage()),
                        );
                      },
                      child: Container(
                        width: 180,
                        padding: const EdgeInsets.symmetric(vertical:80),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 127, 160, 148),
                          borderRadius: BorderRadius.circular(30), // 둥근 사각형 모양
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 0,
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Column(  // 아이콘과 텍스트 세로로 배치
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.color_lens, 
                              size: 100,
                              color: Color.fromARGB(255, 255, 255, 255),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "모양/색 검색",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 255, 255, 255),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20,),
                GestureDetector(
                  onTap: () {
                  // 일정 페이지로 이동
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SchedulePage()),
                    );
                  },
                  child: Container(
                    width: 380,
                    padding: const EdgeInsets.symmetric(vertical:45),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      borderRadius: BorderRadius.circular(30), // 둥근 사각형 모양
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(255, 68, 68, 68).withOpacity(0.5),
                          spreadRadius: 0,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center, // 아이콘과 텍스트가 가로로 중앙 정렬
                      children: <Widget>[
                        Expanded(
                          child: Icon(
                            Icons.medical_information, // 아이콘 추가
                            size: 60,
                            color: Color.fromARGB(255, 127, 160, 148), // 아이콘 색상
                          ),  
                        ),
                        Expanded(
                          child: Text(
                            "오늘 복용할 약",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 108, 136, 126), // 타이틀 색상
                            ),
                          ),
                        ),
                            
                      ],
                    ),
                  ),
                ),
              ],
            ),      
              
            
          _pages[_index], // _index에 따라 해당 페이지를 표시
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        // 하단 네비게이션 바 설정
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home', // 홈 화면
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Schedule', // Schedule 두 번째 위치
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'My Page', // MyPage 세 번째 위치
          ),
        ],
        currentIndex: _index, // 현재 선택된 인덱스 표시
        onTap: _onItemTapped, // 페이지 전환 함수 호출하여 업데이트
      ),
    );
  }
}
