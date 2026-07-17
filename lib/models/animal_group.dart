class AnimalGroup {
  final int? id;
  final int animalId;
  final int groupId;

  const AnimalGroup({
    this.id,
    required this.animalId,
    required this.groupId,
  });

  factory AnimalGroup.fromMap(Map<String, dynamic> map) {
    return AnimalGroup(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      groupId: map['group_id'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'group_id': groupId,
    };
  }

  AnimalGroup copyWith({
    int? id,
    int? animalId,
    int? groupId,
  }) {
    return AnimalGroup(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      groupId: groupId ?? this.groupId,
    );
  }
}