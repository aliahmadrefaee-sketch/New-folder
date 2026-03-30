class TriviaQuestion {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String category;

  TriviaQuestion({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
  });
}
