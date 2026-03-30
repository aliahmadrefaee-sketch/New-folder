import 'dart:async';
import 'package:flutter/material.dart';
import '../data/trivia_database.dart';
import '../models/trivia_question.dart';
import 'result_screen.dart';

class TriviaQuizScreen extends StatefulWidget {
  final String category;

  const TriviaQuizScreen({super.key, required this.category});

  @override
  State<TriviaQuizScreen> createState() => _TriviaQuizScreenState();
}

class _TriviaQuizScreenState extends State<TriviaQuizScreen> {
  late List<TriviaQuestion> _categoryQuestions;
  int _currentIndex = 0;
  int _score = 0;

  static const int _timerDuration = 15;
  int _timeLeft = _timerDuration;
  Timer? _timer;

  bool _isAnswered = false;
  int? _selectedOptionIndex;

  @override
  void initState() {
    super.initState();
    // Filter questions by category
    _categoryQuestions = TriviaDatabase.questions
        .where((q) => q.category == widget.category)
        .toList();

    // Shuffle questions optionally, here we just use the list
    _categoryQuestions.shuffle();

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _timerDuration;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timer?.cancel();
          _handleTimeout();
        }
      });
    });
  }

  void _handleTimeout() {
    // Treat as wrong answer but without a specific selection
    setState(() {
      _isAnswered = true;
      _selectedOptionIndex = null;
    });
    _moveToNextQuestionDelayed();
  }

  void _handleAnswer(int selectedIndex) {
    if (_isAnswered) return;

    _timer?.cancel();
    setState(() {
      _isAnswered = true;
      _selectedOptionIndex = selectedIndex;

      if (selectedIndex == _categoryQuestions[_currentIndex].correctIndex) {
        _score += 10;
      }
    });

    _moveToNextQuestionDelayed();
  }

  void _moveToNextQuestionDelayed() {
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (_currentIndex < _categoryQuestions.length - 1) {
        setState(() {
          _currentIndex++;
          _isAnswered = false;
          _selectedOptionIndex = null;
        });
        _startTimer();
      } else {
        // Navigate to result
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              score: _score,
              totalQuestions: _categoryQuestions.length,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _getOptionColor(int index) {
    if (!_isAnswered) return Theme.of(context).cardTheme.color ?? Colors.white;

    final correctIndex = _categoryQuestions[_currentIndex].correctIndex;

    // Highlight the correct answer green regardless of what user chose
    if (index == correctIndex) {
      return Colors.green;
    }

    // Highlight selected wrong answer red
    if (index == _selectedOptionIndex && index != correctIndex) {
      return Colors.red;
    }

    // Unselected wrong answers stay normal
    return Theme.of(context).cardTheme.color ?? Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    if (_categoryQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.category)),
        body: const Center(
          child: Text('No questions found for this category.'),
        ),
      );
    }

    final question = _categoryQuestions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Challenge'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${_currentIndex + 1}/${_categoryQuestions.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Score: $_score',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: _timeLeft / _timerDuration,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey[300],
                    color: _timeLeft <= 5 ? Colors.red : Colors.green,
                  ),
                ),
                Text(
                  '$_timeLeft',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _timeLeft <= 5
                        ? Colors.red
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  question.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: InkWell(
                      onTap: () => _handleAnswer(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getOptionColor(index),
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          question.options[index],
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontSize: 18,
                            color:
                                _isAnswered &&
                                    (index == question.correctIndex ||
                                        index == _selectedOptionIndex)
                                ? Colors.white
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
