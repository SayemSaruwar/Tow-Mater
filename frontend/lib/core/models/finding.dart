import 'evidence.dart';

class Finding {
  const Finding({
    required this.id,
    required this.label,
    required this.title,
    this.detailNote,
    required this.status,
    required this.source,
    this.confidence,
  });

  final String id;
  final String label;
  final String title;
  final String? detailNote;
  final FindingStatus status;
  final EvidenceSource source;
  final double? confidence;

  Finding copyWith({
    String? id,
    String? label,
    String? title,
    String? detailNote,
    FindingStatus? status,
    EvidenceSource? source,
    double? confidence,
  }) {
    return Finding(
      id: id ?? this.id,
      label: label ?? this.label,
      title: title ?? this.title,
      detailNote: detailNote ?? this.detailNote,
      status: status ?? this.status,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
    );
  }
}
