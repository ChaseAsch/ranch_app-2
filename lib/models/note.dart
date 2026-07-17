class Note {
  final int? id;
  final int animalId;
  final String date;   // Stored as YYYY-MM-DD
  final String note;

  const Note({
    this.id,
    required this.animalId,
    required this.date,
    required this.note,
  });

  /// Convert DB row → Note object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      date: (map['date'] as String).trim(),
      note: (map['note'] as String).trim(),
    );
  }

  /// Convert Note object → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'date': date,
      'note': note,
    };
  }

  /// Create a modified copy
  Note copyWith({
    int? id,
    int? animalId,
    String? date,
    String? note,
  }) {
    return Note(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}
