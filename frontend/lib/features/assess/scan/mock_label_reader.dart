class LabelReadResult {
  const LabelReadResult({
    required this.modelName,
    required this.modelNumber,
  });

  final String modelName;
  final String modelNumber;
}

/// Clearly marked mock label reader for the Round 1 demo.
///
/// NOTE: This will be replaced by the real OCR and AI service in a future
/// phase. No AI or network calls are made here.
class MockLabelReader {
  static LabelReadResult readLabel() {
    return const LabelReadResult(
      modelName: 'Samsung Galaxy A13',
      modelNumber: 'SM-A135F',
    );
  }
}
