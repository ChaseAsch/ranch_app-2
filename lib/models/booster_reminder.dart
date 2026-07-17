class BoosterReminder {
  final int? id;
  final int animalId;
  final int vaccinationId;
  final String dueDate;
  final int completed;

  // NEW: vaccine name from JOIN
  final String? vaccineName;

  BoosterReminder({
    this.id,
    required this.animalId,
    required this.vaccinationId,
    required this.dueDate,
    this.completed = 0,
    this.vaccineName,
  });

  factory BoosterReminder.fromMap(Map<String, dynamic> map) {
    return BoosterReminder(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      vaccinationId: map['vaccination_id'] as int,
      dueDate: map['due_date'] as String,
      completed: map['completed'] ?? 0,
      vaccineName: map['vaccine_name'], // comes from JOIN
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'vaccination_id': vaccinationId,
      'due_date': dueDate,
      'completed': completed,
      'vaccine_name': vaccineName, // not stored in DB, but safe to include
    };
  }
}

