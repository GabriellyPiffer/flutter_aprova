class QuestionOption {
  final String letter;
  final String text;

<<<<<<< HEAD
  const QuestionOption({required this.letter, required this.text});
=======
  QuestionOption({
    required this.letter,
    required this.text,
  });
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
}

class Question {
  final String id;
  final String subject;
  final String topic;
  final String difficulty;
  final String yearAndExam;
  final String questionText;
  final List<QuestionOption> options;
<<<<<<< HEAD

=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  bool isFavorite;

  Question({
    required this.id,
    required this.subject,
    required this.topic,
    required this.difficulty,
    required this.yearAndExam,
    required this.questionText,
    required this.options,
    this.isFavorite = false,
  });
<<<<<<< HEAD
}
=======
}
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
