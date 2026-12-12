import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:week2_first_app/providers/exam_scheduler_provider.dart';
import 'package:week2_first_app/screens/add_exam_screen.dart';

class ExamListScreen extends StatelessWidget {
  const ExamListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('시험기간 일정표'), centerTitle: true),
      body: Consumer<ExamSchedulerProvider>(
        builder: (context, provider, child) {
          final examList = provider.exams;

          if (examList.isEmpty) {
            return const Center(child: Text('등록된 시험 일정이 없습니다.\n일정을 추가해 보세요!'));
          }

          return ListView.builder(
            itemCount: examList.length,
            itemBuilder: (context, index) {
              final exam = examList[index];
              final dDay = exam.remainingDays;
              final dDayText = dDay == 0
                  ? 'D-Day'
                  : (dDay > 0 ? 'D-$dDay' : '종료');

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: dDay >= 0 ? Colors.blue : Colors.grey,
                    child: Text(
                      dDayText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    exam.subject,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: exam.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text('목표: ${exam.studyGoal}'),
                  trailing: Checkbox(
                    value: exam.isCompleted,
                    onChanged: (_) {
                      Provider.of<ExamSchedulerProvider>(
                        context,
                        listen: false,
                      ).toggleExamStatus(exam.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExamScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
