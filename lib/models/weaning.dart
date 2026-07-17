class Weaning {
  final int? id;
  final int animalId;
  final String date;        // Stored as YYYY-MM-DD
  final String? weight;     // Optional, includes unit (e.g. "450 lbs")
  final String? notes;

  const Weaning({
    this.id,
    required this.animalId,
    required this.date,
    this.weight,
    this.notes,
  });

  /// Convert DB row → Weaning object
  factory Weaning.fromMap(Map<String, dynamic> map) {
    return Weaning(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      date: (map['date'] as String).trim(),
      weight: (map['weight'] as String?)?.trim(),
      notes: (map['notes'] as String?)?.trim(),
    );
  }

  /// Convert Weaning object → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'date': date,
      'weight': weight,
      'notes': notes,
    };
  }

  /// Create a modified copy
  Weaning copyWith({
    int? id,
    int? animalId,
    String? date,
    String? weight,
    String? notes,
  }) {
    return Weaning(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      notes: notes ?? this.notes,
    );
  }
}