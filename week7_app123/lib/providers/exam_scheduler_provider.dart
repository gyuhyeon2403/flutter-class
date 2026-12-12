import 'package:flutter/material.dart';
import 'package:week2_first_app/models/exam_model.dart';

class ExamSchedulerProvider with ChangeNotifier {
  final List<ExamModel> _exams = [];

  // D-Day 순(남은 날짜가 적은 순)으로 정렬된 리스트를 반환
  List<ExamModel> get exams {
    final sortedList = List<ExamModel>.from(_exams);
    sortedList.sort((a, b) => a.remainingDays.compareTo(b.remainingDays));
    return sortedList;
  }

  // 새로운 시험 일정 추가
  void addExam({
    required String subject,
    required DateTime examDate,
    required String studyGoal,
  }) {
    final newExam = ExamModel(
      id: DateTime.now().toString(), // 간단한 고유 ID 생성
      subject: subject,
      examDate: examDate,
      studyGoal: studyGoal,
    );
    _exams.add(newExam);
    notifyListeners(); // 상태 변경을 UI에 통지
  }

  // 완료 여부 토글
  void toggleExamStatus(String id) {
    final index = _exams.indexWhere((exam) => exam.id == id);
    if (index != -1) {
      _exams[index].isCompleted = !_exams[index].isCompleted;
      notifyListeners(); // 상태 변경을 UI에 통지
    }
  }
}
