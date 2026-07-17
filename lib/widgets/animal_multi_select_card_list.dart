import 'package:flutter/material.dart';
import '../models/animal.dart';
import 'animal_tile.dart';

class AnimalMultiSelectCardList extends StatelessWidget {
  final List<Animal> animals;
  final Set<int> selectedIds;
  final Function(Set<int>) onSelectionChanged;

  const AnimalMultiSelectCardList({
    super.key,
    required this.animals,
    required this.selectedIds,
    required this.onSelectionChanged,
  });

  void _toggle(Animal a) {
    final updated = Set<int>.from(selectedIds);
    final id = a.id;

    if (id == null) return;

    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    onSelectionChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: animals.map((a) {
        final isSelected = selectedIds.contains(a.id);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AnimalTile(
            animal: a,
            isSelected: isSelected,
            onTap: () => _toggle(a),
          ),
        );
      }).toList(),
    );
  }
}