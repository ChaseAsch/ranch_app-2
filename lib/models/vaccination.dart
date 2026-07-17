class Vaccination {
  final int? id;
  final int animalId;
  final String date;        
  final String vaccine;     

  final String? dose;       
  final String? boosterDue; 
  final String? notes;

  const Vaccination({
    this.id,
    required this.animalId,
    required this.date,
    required this.vaccine,
    this.dose,
    this.boosterDue,
    this.notes,
  });

  factory Vaccination.fromMap(Map<String, dynamic> map) {
    return Vaccination(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      date: (map['date'] as String).trim(),
      vaccine: (map['vaccine'] as String).trim(),
      dose: (map['dose'] as String?)?.trim(),
      boosterDue: (map['booster_due'] as String?)?.trim(),
      notes: (map['notes'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'date': date,
      'vaccine': vaccine,
      'dose': dose,
      'booster_due': boosterDue,
      'notes': notes,
    };
  }

  Vaccination copyWith({
    int? id,
    int? animalId,
    String? date,
    String? vaccine,
    String? dose,
    String? boosterDue,
    String? notes,
  }) {
    return Vaccination(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      date: date ?? this.date,
      vaccine: vaccine ?? this.vaccine,
      dose: dose ?? this.dose,
      boosterDue: boosterDue ?? this.boosterDue,
      notes: notes ?? this.notes,
    );
  }
}
