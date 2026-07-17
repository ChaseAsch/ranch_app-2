class AnimalPhoto {
  final int? id;
  final int animalId;
  final String filePath;   // Local device path to the stored image

  const AnimalPhoto({
    this.id,
    required this.animalId,
    required this.filePath,
  });

  /// Convert DB row → AnimalPhoto object
  factory AnimalPhoto.fromMap(Map<String, dynamic> map) {
    return AnimalPhoto(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      filePath: (map['file_path'] as String).trim(),
    );
  }

  /// Convert AnimalPhoto object → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'file_path': filePath,
    };
  }

  /// Create a modified copy
  AnimalPhoto copyWith({
    int? id,
    int? animalId,
    String? filePath,
  }) {
    return AnimalPhoto(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      filePath: filePath ?? this.filePath,
    );
  }
}