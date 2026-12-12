import 'package:flutter/material.dart';

import 'package:week14_app/screens/minesweeper_screen.dart';

void main() {
  runApp(const MinesweeperApp());
}

/// 한국어 지뢰찾기 애플리케이션의 루트 위젯입니다.
class MinesweeperApp extends StatelessWidget {
  /// [MinesweeperApp] 인스턴스를 생성합니다.
  const MinesweeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '지뢰찾기',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MinesweeperScreen(),
    );
  }
}
