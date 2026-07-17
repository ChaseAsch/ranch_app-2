import 'package:flutter/material.dart';

class IdentificationSection extends StatelessWidget {
  final TextEditingController tagController;
  final TextEditingController otherTagColorController;
  final TextEditingController eidController;
  final TextEditingController customSpeciesController;

  final String? selectedTagColor;
  final String? selectedSpecies;
  final String? selectedSex;

  final bool eidEnabled;

  final List<String> tagColors;
  final Map<String, List<String>> speciesSexMap;

  final ValueChanged<String?> onTagColorChanged;
  final ValueChanged<String?> onSpeciesChanged;
  final ValueChanged<String?> onSexChanged;
  final ValueChanged<bool> onEidToggle;

  const IdentificationSection({
    super.key,
    required this.tagController,
    required this.otherTagColorController,
    required this.eidController,
    required this.customSpeciesController,
    required this.selectedTagColor,
    required this.selectedSpecies,
    required this.selectedSex,
    required this.eidEnabled,
    required this.tagColors,
    required this.speciesSexMap,
    required this.onTagColorChanged,
    required this.onSpeciesChanged,
    required this.onSexChanged,
    required this.onEidToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Identification", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),

        // Tag #
        TextFormField(
          controller: tagController,
          decoration: const InputDecoration(labelText: "Tag Number"),
          validator: (v) => v == null || v.isEmpty ? "Required" : null,
        ),
        const SizedBox(height: 12),

        // Tag Color
        DropdownButtonFormField<String>(
          initialValue: selectedTagColor,
          items: tagColors
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onTagColorChanged,
          decoration: const InputDecoration(labelText: "Tag Color"),
        ),
        if (selectedTagColor == "Other")
          TextFormField(
            controller: otherTagColorController,
            decoration: const InputDecoration(labelText: "Custom Tag Color"),
          ),
        const SizedBox(height: 12),

        // Species
        DropdownButtonFormField<String>(
          initialValue: selectedSpecies,
          items: speciesSexMap.keys
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: onSpeciesChanged,
          decoration: const InputDecoration(labelText: "Species"),
          validator: (v) => v == null ? "Required" : null,
        ),
        if (selectedSpecies == "Other")
          TextFormField(
            controller: customSpeciesController,
            decoration: const InputDecoration(labelText: "Custom Species"),
          ),
        const SizedBox(height: 12),

        // Sex
        if (selectedSpecies != null)
          DropdownButtonFormField<String>(
            initialValue: selectedSex,
            items: speciesSexMap[selectedSpecies]!
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: onSexChanged,
            decoration: const InputDecoration(labelText: "Sex"),
            validator: (v) => v == null ? "Required" : null,
          ),
        const SizedBox(height: 12),

        // EID Toggle
        SwitchListTile(
          title: const Text("Use EID"),
          value: eidEnabled,
          onChanged: onEidToggle,
        ),
        if (eidEnabled)
          TextFormField(
            controller: eidController,
            decoration: const InputDecoration(labelText: "EID Number"),
          ),
      ],
    );
  }
}
