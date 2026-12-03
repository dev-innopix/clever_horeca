enum ModuleFormat {
  flashcard('FLASHCARD'),
  video('VIDEO'),
  article('ARTICLE'),
  quiz('QUIZ');

  final String badgeLabel;
  const ModuleFormat(this.badgeLabel);
}

class FlashcardItem {
  final String front;
  final String back;
  final String hint;

  const FlashcardItem({
    required this.front,
    required this.back,
    required this.hint,
  });
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class LearningModule {
  final String id;
  final String title;
  final String description;
  final ModuleFormat format;
  final String durationLabel;
  final int xp;
  final String thumbnailUrl;
  final List<String> articleParagraphs;
  final List<FlashcardItem> flashcards;
  final QuizQuestion? quizData;

  const LearningModule({
    required this.id,
    required this.title,
    required this.description,
    required this.format,
    required this.durationLabel,
    required this.xp,
    required this.thumbnailUrl,
    this.articleParagraphs = const [],
    this.flashcards = const [],
    this.quizData,
  });
}

class LearningTrack {
  final String id;
  final String title;
  final String subtitle;
  final String bannerImage;
  final List<LearningModule> modules;

  const LearningTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.bannerImage,
    required this.modules,
  });
}
