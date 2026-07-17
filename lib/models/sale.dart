class Sale {
  final int? id;
  final int animalId;
  final String date;

  final String? buyer;
  final double? price;
  final double? weight; 
  final String? notes;

  Sale({
    this.id,
    required this.animalId,
    required this.date,
    this.buyer,
    this.price,
    this.weight,
    this.notes,
  });

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      animalId: map['animal_id'] as int,
      date: (map['date'] as String).trim(),
      buyer: (map['buyer'] as String?)?.trim(),
      price: map['price'] != null ? (map['price'] as num).toDouble() : null,
      weight: map['weight'] != null ? (map['weight'] as num).toDouble() : null,
      notes: (map['notes'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'animal_id': animalId,
      'date': date,
      'buyer': buyer,
      'price': price,
      'weight': weight,
      'notes': notes,
    };
  }

  Sale copyWith({
    int? id,
    int? animalId,
    String? date,
    String? buyer,
    double? price,
    double? weight,
    String? notes,
  }) {
    return Sale(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      date: date ?? this.date,
      buyer: buyer ?? this.buyer,
      price: price ?? this.price,
      weight: weight ?? this.weight,
      notes: notes ?? this.notes,
    );
  }
}
