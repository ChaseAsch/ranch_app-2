import 'package:flutter/material.dart';
import '../models/animal.dart';
import '../theme.dart';
import 'animal_filter_screen.dart';
import '../database/database_helper.dart';

class AnimalMultiSelectScreen extends StatefulWidget {
  final List<int> initialSelectedIds;
  final List<int> excludeIds;
  final bool hideSoldAndDead;

  const AnimalMultiSelectScreen({
    super.key,
    required this.initialSelectedIds,
    this.excludeIds = const [],
    this.hideSoldAndDead = true,
  });

  @override
  State<AnimalMultiSelectScreen> createState() =>
      _AnimalMultiSelectScreenState();
}

class _AnimalMultiSelectScreenState extends State<AnimalMultiSelectScreen> {
  final db = DatabaseHelper.instance;

  List<Animal> _allAnimals = [];
  List<Animal> _filteredAnimals = [];

  final Set<int> _selectedIds = {};
  AnimalFilterConfig _filterConfig = const AnimalFilterConfig();

  bool _loading = true;

  // Collapsible panel state
  bool _groupsExpanded = false;

  // Auto-detected categories
  List<String> _speciesList = [];
  List<String> _sexList = [];
  List<String> _tagColorList = [];

  // Selected chips
  final Set<String> _selectedSpecies = {};
  final Set<String> _selectedSex = {};
  final Set<String> _selectedTagColors = {};

  @override
  void initState() {
    super.initState();
    _selectedIds.addAll(widget.initialSelectedIds);
    _loadAnimals();
  }

  // ------------------------------------------------------------
  // LOAD ANIMALS + AUTO-DETECT GROUP CATEGORIES
  // ------------------------------------------------------------
  Future<void> _loadAnimals() async {
    setState(() => _loading = true);

    final animals = await db.getAllAnimalsAsModels();
    List<Animal> list = animals;

    // Hide Sold/Dead
    if (widget.hideSoldAndDead) {
      list = list.where((a) {
        final notes = (a.notes ?? '').toUpperCase();
        return !(notes.contains('[SOLD]') || notes.contains('[DEAD]'));
      }).toList();
    }

    // Exclude IDs
    list = list.where((a) => !widget.excludeIds.contains(a.id)).toList();

    // Auto-detect species, sex, tag colors
    _speciesList = list.map((a) => a.species).toSet().toList()..sort();
    _sexList = list.map((a) => a.sex).toSet().toList()..sort();
    _tagColorList = list.map((a) => a.tagColor ?? "None").toSet().toList()
      ..sort();

    setState(() {
      _allAnimals = list;
      _applyFilters();
      _loading = false;
    });
  }

  // ------------------------------------------------------------
  // APPLY FILTERS + GROUP CHIP LOGIC
  // ------------------------------------------------------------
  void _applyFilters() {
    List<Animal> list = List.of(_allAnimals);

    // Apply filter screen filters
    if (_filterConfig.species != null) {
      final s = _filterConfig.species!.toLowerCase();
      list = list.where((a) => a.species.toLowerCase() == s).toList();
    }

    if (_filterConfig.sex != null) {
      final sx = _filterConfig.sex!.toLowerCase();
      list = list.where((a) => a.sex.toLowerCase() == sx).toList();
    }

    if (_filterConfig.tagColor != null) {
      final c = _filterConfig.tagColor!.toLowerCase();
      if (c == "none") {
        list = list.where((a) => a.tagColor == null).toList();
      } else {
        list = list.where(
          (a) => (a.tagColor ?? '').toLowerCase() == c,
        ).toList();
      }
    }

    // Tag range
    if (_filterConfig.tagStart != null || _filterConfig.tagEnd != null) {
      final start = _filterConfig.tagStart;
      final end = _filterConfig.tagEnd;

      list = list.where((a) {
        final tag = a.tag;
        if (tag.isEmpty) return false;
        if (start != null && tag.compareTo(start) < 0) return false;
        if (end != null && tag.compareTo(end) > 0) return false;
        return true;
      }).toList();
    }

    setState(() => _filteredAnimals = list);
  }

  // ------------------------------------------------------------
  // CHIP SELECTION LOGIC
  // ------------------------------------------------------------
  void _toggleSpecies(String species) {
    setState(() {
      if (_selectedSpecies.contains(species)) {
        _selectedSpecies.remove(species);
        _selectedIds.removeWhere((id) {
          final a = _allAnimals.firstWhere((x) => x.id == id);
          return a.species == species;
        });
      } else {
        _selectedSpecies.add(species);
        _selectedIds.addAll(
          _allAnimals.where((a) => a.species == species).map((a) => a.id!),
        );
      }
    });
  }

  void _toggleSex(String sex) {
    setState(() {
      if (_selectedSex.contains(sex)) {
        _selectedSex.remove(sex);
        _selectedIds.removeWhere((id) {
          final a = _allAnimals.firstWhere((x) => x.id == id);
          return a.sex == sex;
        });
      } else {
        _selectedSex.add(sex);
        _selectedIds.addAll(
          _allAnimals.where((a) => a.sex == sex).map((a) => a.id!),
        );
      }
    });
  }

  void _toggleTagColor(String color) {
    setState(() {
      if (_selectedTagColors.contains(color)) {
        _selectedTagColors.remove(color);
        _selectedIds.removeWhere((id) {
          final a = _allAnimals.firstWhere((x) => x.id == id);
          final c = a.tagColor ?? "None";
          return c == color;
        });
      } else {
        _selectedTagColors.add(color);
        _selectedIds.addAll(
          _allAnimals.where((a) {
            final c = a.tagColor ?? "None";
            return c == color;
          }).map((a) => a.id!),
        );
      }
    });
  }

  // ------------------------------------------------------------
  // UI HELPERS
  // ------------------------------------------------------------
  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: RanchTheme.saddleBrownDark,
        labelStyle: TextStyle(
          color: selected ? Colors.white : RanchTheme.saddleBrownDark,
        ),
        shape: StadiumBorder(
          side: BorderSide(
            color: RanchTheme.saddleBrownDark,
            width: selected ? 0 : 1,
          ),
        ),
        backgroundColor: Colors.white,
      ),
    );
  }

  // ------------------------------------------------------------
  // SELECTION
  // ------------------------------------------------------------
  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _selectedSpecies.clear();
      _selectedSex.clear();
      _selectedTagColors.clear();
    });
  }

  void _done() {
    Navigator.of(context).pop<List<int>>(_selectedIds.toList());
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Animals'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push<AnimalFilterConfig>(
                context,
                MaterialPageRoute(
                  builder: (_) => AnimalFilterScreen(initial: _filterConfig),
                ),
              );
              if (result != null) {
                setState(() => _filterConfig = result);
                _applyFilters();
              }
            },
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Collapsible header
                ListTile(
                  title: Text(
                    _groupsExpanded
                        ? "▲ Group Selection"
                        : "▼ Group Selection",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onTap: () {
                    setState(() => _groupsExpanded = !_groupsExpanded);
                  },
                ),

                // Expanded panel
                if (_groupsExpanded)
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      children: [
                        const Text(
                          "Species:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Wrap(
                          children: _speciesList
                              .map(
                                (s) => _buildChip(
                                  label: s,
                                  selected: _selectedSpecies.contains(s),
                                  onTap: () => _toggleSpecies(s),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),

                        const Text(
                          "Sex:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Wrap(
                          children: _sexList
                              .map(
                                (s) => _buildChip(
                                  label: s,
                                  selected: _selectedSex.contains(s),
                                  onTap: () => _toggleSex(s),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),

                        const Text(
                          "Tag Color:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Wrap(
                          children: _tagColorList
                              .map(
                                (c) => _buildChip(
                                  label: c,
                                  selected: _selectedTagColors.contains(c),
                                  onTap: () => _toggleTagColor(c),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                // Animal list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _filteredAnimals.length,
                    itemBuilder: (context, index) {
                      final animal = _filteredAnimals[index];
                      final id = animal.id!;

                      final tagLabel = animal.tag.isEmpty
                          ? "No Tag"
                          : "${animal.tagColor ?? ''} ${animal.tag}".trim();

                      return CheckboxListTile(
                        value: _selectedIds.contains(id),
                        onChanged: (_) => _toggleSelection(id),
                        activeColor: RanchTheme.saddleBrownDark,
                        title: Text("$tagLabel • ${animal.species}"),
                        subtitle: Text(animal.breed ?? ""),
                      );
                    },
                  ),
                ),
              ],
            ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: RanchTheme.saddleBrownDark.withValues(alpha: 60),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Selected: ${_selectedIds.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _clearSelection,
                child: const Text('Clear'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _done,
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
