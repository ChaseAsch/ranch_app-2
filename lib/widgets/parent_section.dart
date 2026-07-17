import 'package:flutter/material.dart';

class ParentSection extends StatelessWidget {
  final bool parentToggle;
  final ValueChanged<bool> onToggleChanged;

  // DAM
  final TextEditingController damTagController;
  final TextEditingController damBreedController;
  final String? damTagColor;
  final TextEditingController damOtherColorController;
  final ValueChanged<String?> onDamColorChanged;
  final VoidCallback onSelectExistingDam;

  // SIRE
  final TextEditingController sireTagController;
  final TextEditingController sireBreedController;
  final String? sireTagColor;
  final TextEditingController sireOtherColorController;
  final ValueChanged<String?> onSireColorChanged;
  final VoidCallback onSelectExistingSire;

  // Add parents to breeding group
  final bool addParentsToBreedingGroup;
  final ValueChanged<bool> onAddParentsToBreedingGroupChanged;

  const ParentSection({
    super.key,
    required this.parentToggle,
    required this.onToggleChanged,

    // DAM
    required this.damTagController,
    required this.damBreedController,
    required this.damTagColor,
    required this.damOtherColorController,
    required this.onDamColorChanged,
    required this.onSelectExistingDam,

    // SIRE
    required this.sireTagController,
    required this.sireBreedController,
    required this.sireTagColor,
    required this.sireOtherColorController,
    required this.onSireColorChanged,
    required this.onSelectExistingSire,

    // Breeding group toggle
    required this.addParentsToBreedingGroup,
    required this.onAddParentsToBreedingGroupChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // MAIN TOGGLE
        SwitchListTile(
          title: const Text("Add Parents"),
          value: parentToggle,
          onChanged: onToggleChanged,
        ),

        if (parentToggle) ...[
          // BREEDING GROUP TOGGLE
          SwitchListTile(
            title: const Text("Add Parents to Breeding Group"),
            value: addParentsToBreedingGroup,
            onChanged: onAddParentsToBreedingGroupChanged,
          ),

          const SizedBox(height: 16),
          const Text("Dam", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          // DAM TAG NUMBER
          TextFormField(
            controller: damTagController,
            decoration: const InputDecoration(labelText: "Dam Tag Number"),
          ),

          // DAM TAG COLOR
          DropdownButtonFormField<String>(
            initialValue: damTagColor,
            decoration: const InputDecoration(labelText: "Dam Tag Color"),
            items: [
              "None",
              "Red",
              "Blue",
              "Green",
              "Yellow",
              "Orange",
              "Purple",
              "White",
              "Black",
              "Other",
            ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: onDamColorChanged,
          ),

          if (damTagColor == "Other")
            TextFormField(
              controller: damOtherColorController,
              decoration: const InputDecoration(labelText: "Custom Dam Tag Color"),
            ),

          // DAM BREED
          TextFormField(
            controller: damBreedController,
            decoration: const InputDecoration(labelText: "Dam Breed (optional)"),
          ),

          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onSelectExistingDam,
            child: const Text("Select Existing Dam"),
          ),

          const SizedBox(height: 24),
          const Text("Sire", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          // SIRE TAG NUMBER
          TextFormField(
            controller: sireTagController,
            decoration: const InputDecoration(labelText: "Sire Tag Number"),
          ),

          // SIRE TAG COLOR
          DropdownButtonFormField<String>(
            initialValue: sireTagColor,
            decoration: const InputDecoration(labelText: "Sire Tag Color"),
            items: [
              "None",
              "Red",
              "Blue",
              "Green",
              "Yellow",
              "Orange",
              "Purple",
              "White",
              "Black",
              "Other",
            ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: onSireColorChanged,
          ),

          if (sireTagColor == "Other")
            TextFormField(
              controller: sireOtherColorController,
              decoration: const InputDecoration(labelText: "Custom Sire Tag Color"),
            ),

          // SIRE BREED
          TextFormField(
            controller: sireBreedController,
            decoration: const InputDecoration(labelText: "Sire Breed (optional)"),
          ),

          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onSelectExistingSire,
            child: const Text("Select Existing Sire"),
          ),
        ],
      ],
    );
  }
}
