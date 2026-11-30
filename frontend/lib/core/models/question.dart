enum QuestionSection { a, b }

enum QuestionType { single, multi, text }

class QuestionDef {
  const QuestionDef({
    required this.id,
    required this.section,
    required this.prompt,
    required this.type,
    this.options = const [],
  });

  final String id;
  final QuestionSection section;
  final String prompt;
  final QuestionType type;
  final List<String> options;

  QuestionDef copyWith({
    String? id,
    QuestionSection? section,
    String? prompt,
    QuestionType? type,
    List<String>? options,
  }) {
    return QuestionDef(
      id: id ?? this.id,
      section: section ?? this.section,
      prompt: prompt ?? this.prompt,
      type: type ?? this.type,
      options: options ?? this.options,
    );
  }
}
