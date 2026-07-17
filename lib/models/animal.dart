class Animal {
  final int? id;
  final String tag;
  final String? tagColor;
  final String? eid;
  final String species;
  final String sex;
  final String? breed;
  final String? birthDate;
  final double? birthWeight;

  // Parents
  final String? dam;
  final String? damColor;
  final String? sire;
  final String? sireColor;

  final String? notes;
  final String? photoPath;

  Animal({
    this.id,
    required this.tag,
    this.tagColor,
    this.eid,
    required this.species,
    required this.sex,
    this.breed,
    this.birthDate,
    this.birthWeight,
    this.dam,
    this.damColor,
    this.sire,
    this.sireColor,
    this.notes,
    this.photoPath,
  });

  // ------------------------------------------------------------
  // FROM MAP (SAFE, NULL-PROOF)
  // ------------------------------------------------------------
  factory Animal.fromMap(Map<String, dynamic> map) {
    return Animal(
      id: map['id'] as int?,

      // Required fields — now safely default to empty string if null
      tag: (map['tag'] as String? ?? '').trim(),
      species: (map['species'] as String? ?? '').trim(),
      sex: (map['sex'] as String? ?? '').trim(),

      // Optional fields
      tagColor: (map['tagColor'] as String?)?.trim(),
      eid: (map['eid'] as String?)?.trim(),
      breed: (map['breed'] as String?)?.trim(),
      birthDate: (map['birthDate'] as String?)?.trim(),

      birthWeight: map['birthWeight'] == null
          ? null
          : (map['birthWeight'] is num
              ? (map['birthWeight'] as num).toDouble()
              : double.tryParse(map['birthWeight'].toString())),

      dam: (map['dam'] as String?)?.trim(),
      damColor: (map['damColor'] as String?)?.trim(),
      sire: (map['sire'] as String?)?.trim(),
      sireColor: (map['sireColor'] as String?)?.trim(),
      notes: (map['notes'] as String?)?.trim(),
      photoPath: (map['photoPath'] as String?)?.trim(),
    );
  }

  // ------------------------------------------------------------
  // TO MAP
  // ------------------------------------------------------------
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tag': tag,
      'tagColor': tagColor,
      'eid': eid,
      'species': species,
      'sex': sex,
      'breed': breed,
      'birthDate': birthDate,
      'birthWeight': birthWeight,
      'dam': dam,
      'damColor': damColor,
      'sire': sire,
      'sireColor': sireColor,
      'notes': notes,
      'photoPath': photoPath,
    };
  }

  // ------------------------------------------------------------
  // COPY WITH
  // ------------------------------------------------------------
  Animal copyWith({
    int? id,
    String? tag,
    String? tagColor,
    String? eid,
    String? species,
    String? sex,
    String? breed,
    String? birthDate,
    double? birthWeight,
    String? dam,
    String? damColor,
    String? sire,
    String? sireColor,
    String? notes,
    String? photoPath,
  }) {
    return Animal(
      id: id ?? this.id,
      tag: tag ?? this.tag,
      tagColor: tagColor ?? this.tagColor,
      eid: eid ?? this.eid,
      species: species ?? this.species,
      sex: sex ?? this.sex,
      breed: breed ?? this.breed,
      birthDate: birthDate ?? this.birthDate,
      birthWeight: birthWeight ?? this.birthWeight,
      dam: dam ?? this.dam,
      damColor: damColor ?? this.damColor,
      sire: sire ?? this.sire,
      sireColor: sireColor ?? this.sireColor,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
