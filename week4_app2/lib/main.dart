import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ProfileHeaderScreen(),
    );
  }
}

// 1. 첫 번째 화면 (프로필 화면)
class ProfileHeaderScreen extends StatelessWidget {
  const ProfileHeaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundImage: NetworkImage('https://picsum.photos/200'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '정규현',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '컴퓨터소프트웨어전공',
                        style: TextStyle(fontSize: 15, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 버튼 클릭 및 화면 이동 (Navigator.push 사용)
            ElevatedButton(
              onPressed: () {
                // Navigator.push: 새 화면(DetailScreen)을 위로 쌓으며 이동
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DetailScreen()),
                );
              },
              child: const Text('상세 프로필 보기'),
            ),
          ],
        ),
      ),
    );
  }
}

// 2. 두 번째 화면 (상세 화면)
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('상세 프로필')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('정규현의 상세 프로필 페이지입니다.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),

            // 이전 화면으로 돌아가기 (Navigator.pop 사용)
            ElevatedButton(
              onPressed: () {
                // Navigator.pop: 현재 화면을 제거하고 이전 화면으로 돌아감
                Navigator.pop(context);
              },
              child: const Text('이전 화면으로 돌아가기'),
            ),
          ],
        ),
      ),
    );
  }
}
