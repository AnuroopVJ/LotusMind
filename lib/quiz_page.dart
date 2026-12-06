import 'package:flutter/material.dart';

class QuizQuestion {
  QuizQuestion({required this.question, required this.options, required this.answerIndex});
  final String question;
  final List<String> options;
  final int answerIndex;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        question: json['question'] as String,
        options: List<String>.from(json['options']),
        answerIndex: (json['answerIndex'] as num).toInt(),
      );
}

class QuizTestPage extends StatefulWidget {
  const QuizTestPage({super.key, required this.title, required this.questions});
  final String title;
  final List<QuizQuestion> questions;

  @override
  State<QuizTestPage> createState() => _QuizTestPageState();
}

class _QuizTestPageState extends State<QuizTestPage> {
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _submitted = false;
  bool _quizFinished = false;

  void _submitAnswer() {
    if (_selectedOption == null) return;
    final q = widget.questions[_currentIndex];
    if (_selectedOption == q.answerIndex) {
      _score++;
    }
    setState(() => _submitted = true);
  }

  void _nextQuestion() {
    setState(() {
      if (_currentIndex < widget.questions.length - 1) {
        _currentIndex++;
        _selectedOption = null;
        _submitted = false;
      } else {
        _quizFinished = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (_quizFinished) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title), centerTitle: true),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events, size: 64, color: scheme.primary),
                const SizedBox(height: 16),
                const Text('Quiz Completed! 🎉', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text('Your Score: $_score out of ${widget.questions.length}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Study Assistant'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = widget.questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: (_currentIndex + 1) / widget.questions.length),
            const SizedBox(height: 16),
            Text('Question ${_currentIndex + 1} of ${widget.questions.length}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Text(q.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ...List.generate(q.options.length, (i) {
              final isCorrect = i == q.answerIndex;
              final isSelected = _selectedOption == i;
              Color? cardColor;
              if (_submitted) {
                if (isCorrect) cardColor = Colors.green.shade100;
                else if (isSelected) cardColor = Colors.red.shade100;
              } else if (isSelected) {
                cardColor = scheme.primaryContainer;
              }

              return Card(
                color: cardColor,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: RadioListTile<int>(
                  title: Text(q.options[i]),
                  value: i,
                  groupValue: _selectedOption,
                  onChanged: _submitted ? null : (val) => setState(() => _selectedOption = val),
                ),
              );
            }),
            const Spacer(),
            if (!_submitted)
              FilledButton(
                onPressed: _selectedOption == null ? null : _submitAnswer,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: const Text('Submit Answer'),
              )
            else
              FilledButton(
                onPressed: _nextQuestion,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: Text(_currentIndex == widget.questions.length - 1 ? 'Finish Quiz' : 'Next Question'),
              ),
          ],
        ),
      ),
    );
  }
}
