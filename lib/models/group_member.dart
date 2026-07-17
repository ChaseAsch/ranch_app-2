class GroupMember {
  final int? id;
  final int groupId;
  final int animalId;

  const GroupMember({
    this.id,
    required this.groupId,
    required this.animalId,
  });

  /// Convert DB row → GroupMember object
  factory GroupMember.fromMap(Map<String, dynamic> map) {
    return GroupMember(
      id: map['id'] as int?,
      groupId: map['group_id'] as int,
      animalId: map['animal_id'] as int,
    );
  }

  /// Convert GroupMember object → DB row
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'animal_id': animalId,
    };
  }

  /// Create a modified copy
  GroupMember copyWith({
    int? id,
    int? groupId,
    int? animalId,
  }) {
    return GroupMember(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      animalId: animalId ?? this.animalId,
    );
  }
}