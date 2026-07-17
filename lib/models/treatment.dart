class Treatment {
  final int? id;
  final int animalId;
  final String date;
  final String treatment;

  final String? medication;
  final String? dosage;
  final String? reason;
  final String? notes;

  Treatment({
    this.id,
    required this.animalId,
    required this.date,
    required this.treatment,
    this.medication,
    this.dosage,
    this.reason,
    this.notes,
  });

  Treatment copyWith({
    int? id,
    int? animalId,
    String? date,
    String? treatment,
    String? medication,
    String? dosage,
    String? reason,
    String? notes,
  }) {
    return Treatment(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      date: date ?? this.date,
      treatment: treatment ?? this.treatment,
      medication: medication ?? this.medication,
      dosage: dosage ?? this.dosage,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
    );
  }

  factory Treatment.fromMap(Map<String, dynamic> map) {
    return Treatment(
      id: map['id'],
      animalId: map['animal_id'],        
      date: map['date'],
      treatment: map['treatment'],
      medication: map['medication'],
      dosage: map['dosage'],
      reason: map['reason'],
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,            
      'date': date,
      'treatment': treatment,
      'medication': medication,
      'dosage': dosage,
      'reason': reason,
      'notes': notes,
    };
  }
}
