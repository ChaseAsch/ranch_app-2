class Group {
  final int? id;
  final String name;
  final String? description;

  const Group({
    this.id,
    required this.name,
    this.description,
  });

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'] as int?,
      name: (map['name'] as String).trim(),
      description: (map['description'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  Group copyWith({
    int? id,
    String? name,
    String? description,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }
}