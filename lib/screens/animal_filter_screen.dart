import 'package:flutter/material.dart';

/// ------------------------------------------------------------
/// FILTER CONFIG MODEL
/// ------------------------------------------------------------
class AnimalFilterConfig {
  final String? species;
  final String? sex;
  final String? tagColor;   // "No Tag" means untagged (tagColor = null)
  final String? groupId;
  final String? tagStart;
  final String? tagEnd;

  const AnimalFilterConfig({
    this.species,
    this.sex,
    this.tagColor,
    this.groupId,
    this.tagStart,
    this.tagEnd,
  });

  bool get isEmpty =>
      species == null &&
      sex == null &&
      tagColor == null &&
      groupId == null &&
      tagStart == null &&
      tagEnd == null;
}

/// ------------------------------------------------------------
/// FILTER SCREEN
/// ------------------------------------------------------------
class AnimalFilterScreen extends StatefulWidget {
  final AnimalFilterConfig initial;

  const AnimalFilterScreen({
    super.key,
    required this.initial,
  });

  @override
  State<AnimalFilterScreen> createState() => _AnimalFilterScreenState();
}

class _AnimalFilterScreenState extends State<AnimalFilterScreen> {
  String? _species;
  String? _sex;
  String? _tagColor; // "No Tag" means untagged
  String? _groupId;

  final TextEditingController _tagStartController = TextEditingController();
  final TextEditingController _tagEndController = TextEditingController();

  /// ------------------------------------------------------------
  /// STATIC OPTIONS
  /// ------------------------------------------------------------
  final List<String> _speciesOptions = const [
    'Cattle',
    'Sheep',
    'Goats',
    'Pigs',
    'Horses',
    'Bison',
    'Llamas',
    'Alpacas',
    'Other',
  ];

  Map<String, List<String>> get _speciesSexMap => {
        'Cattle': ['Cow', 'Bull', 'Heifer', 'Steer'],
        'Sheep': ['Ewe', 'Ram', 'Wether'],
        'Goats': ['Doe', 'Buck', 'Wether'],
        'Pigs': ['Sow', 'Boar', 'Gilt', 'Barrow'],
        'Horses': ['Mare', 'Stallion', 'Gelding'],
        'Bison': ['Cow', 'Bull'],
        'Llamas': ['Female', 'Male'],
        'Alpacas': ['Female', 'Male'],
        'Other': ['Female', 'Male'],
      };

  List<String> get _sexOptions =>
      _species != null ? (_speciesSexMap[_species] ?? []) : [];

  /// ⭐ Updated tag color options — includes "No Tag"
  final List<String> _tagColorOptions = const [
    'No Tag',   // NEW — maps to tagColor = null
    'Yellow',
    'Blue',
    'Green',
    'Red',
    'Orange',
    'White',
    'Pink',
    'Purple',
  ];

  /// Group filter options — aligned with your rules
  final List<Map<String, String>> _groupOptions = const [
    {'id': 'Sold', 'name': 'Sold'},
    {'id': 'Dead', 'name': 'Dead'},
    {'id': 'User', 'name': 'User Groups'},
  ];

  /// ------------------------------------------------------------
  /// INIT
  /// ------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _species = widget.initial.species;
    _sex = widget.initial.sex;
    _tagColor = widget.initial.tagColor; // "No Tag" or a real color
    _groupId = widget.initial.groupId;

    _tagStartController.text = widget.initial.tagStart ?? '';
    _tagEndController.text = widget.initial.tagEnd ?? '';
  }

  /// ------------------------------------------------------------
  /// APPLY FILTERS
  /// ------------------------------------------------------------
  void _apply() {
    Navigator.of(context).pop(
      AnimalFilterConfig(
        species: _species,
        sex: _sex,
        tagColor: _tagColor, // "No Tag" means untagged
        groupId: _groupId,
        tagStart: _tagStartController.text.trim().isEmpty
            ? null
            : _tagStartController.text.trim(),
        tagEnd: _tagEndController.text.trim().isEmpty
            ? null
            : _tagEndController.text.trim(),
      ),
    );
  }

  /// ------------------------------------------------------------
  /// CLEAR FILTERS
  /// ------------------------------------------------------------
  void _clear() {
    setState(() {
      _species = null;
      _sex = null;
      _tagColor = null;
      _groupId = null;
      _tagStartController.clear();
      _tagEndController.clear();
    });
  }

  /// ------------------------------------------------------------
  /// BUILD
  /// ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Animals'),
        actions: [
          TextButton(
            onPressed: _clear,
            child: const Text('Clear'),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            /// SPECIES
            const Text('Species', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _speciesOptions.map((s) {
                final selected = _species == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _species = selected ? null : s;
                      _sex = null; // reset sex when species changes
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            /// SEX
            const Text('Sex', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sexOptions.map((sx) {
                final selected = _sex == sx;
                return ChoiceChip(
                  label: Text(sx),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _sex = selected ? null : sx);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            /// TAG COLOR
            const Text('Tag Color', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _tagColor,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Select Tag Color',
              ),
              items: _tagColorOptions
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _tagColor = v;

                  // If "No Tag" is selected → disable tag range
                  if (v == "No Tag") {
                    _tagStartController.clear();
                    _tagEndController.clear();
                  }
                });
              },
            ),

            const SizedBox(height: 16),

            /// GROUP FILTER
            const Text('Group', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _groupId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Select Group',
              ),
              items: _groupOptions
                  .map((g) => DropdownMenuItem(
                        value: g['id'],
                        child: Text(g['name']!),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _groupId = v),
            ),

            const SizedBox(height: 16),

            /// TAG RANGE
            const Text('Tag Range', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagStartController,
                    enabled: _tagColor != "No Tag",
                    decoration: const InputDecoration(
                      labelText: 'Start',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _tagEndController,
                    enabled: _tagColor != "No Tag",
                    decoration: const InputDecoration(
                      labelText: 'End',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: _apply,
            child: const Text('Apply Filters'),
          ),
        ),
      ),
    );
  }
}