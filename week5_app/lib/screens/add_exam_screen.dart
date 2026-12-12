import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:week2_first_app/providers/exam_scheduler_provider.dart';

class AddExamScreen extends StatefulWidget {
  const AddExamScreen({Key? key}) : super(key: key);

  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  final _formKey = GlobalKey<FormState>();
  String _subject = '';
  String _studyGoal = '';
  DateTime? _selectedDate;

  void _submitData() {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('모든 항목을 입력하고 날짜를 선택해주세요.')));
      return;
    }

    _formKey.currentState!.save();

    Provider.of<ExamSchedulerProvider>(context, listen: false).addExam(
      subject: _subject,
      examDate: _selectedDate!,
      studyGoal: _studyGoal,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('일정 추가')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: '과목명'),
                validator: (value) => value!.isEmpty ? '과목명을 입력하세요.' : null,
                onSaved: (value) => _subject = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: '당일 공부 목표'),
                validator: (value) => value!.isEmpty ? '공부 목표를 입력하세요.' : null,
                onSaved: (value) => _studyGoal = value!,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedDate == null
                        ? '선택된 날짜 없음'
                        : '시험 날짜: ${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}',
                  ),
                  TextButton(
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          _selectedDate = pickedDate;
                        });
                      }
                    },
                    child: const Text('날짜 선택'),
                  ),
                ],
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('일정 등록하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
