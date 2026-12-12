// exam_model.dart
class ExamModel {
  final String id;
  final String subject;
  final DateTime examDate;
  final String studyGoal;
  bool isCompleted;

  ExamModel({
    required this.id,
    required this.subject,
    required this.examDate,
    required this.studyGoal,
    this.isCompleted = false,
  });

  // 남은 D-Day를 계산하는 Getter 수식 (당일이면 D-Day, 지났으면 기한 만료, 남았으면 D-N)
  int get remainingDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(examDate.year, examDate.month, examDate.day);
    return targetDate.difference(today).inDays;
  }
}
