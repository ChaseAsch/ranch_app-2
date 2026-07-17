import 'dart:io';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/animal.dart';
import '../models/group.dart';
import 'animal_detail_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final db = DatabaseHelper.instance;

  List<Animal> _allAnimals = [];
  List<Animal> _filteredAnimals = [];
  List<Group> _groups = [];

  Group? _selectedGroup;
  String _searchQuery = "";

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // ------------------------------------------------------------
  // LOAD ANIMALS + GROUPS
  // ------------------------------------------------------------
  Future<void> _loadInitialData() async {
    setState(() => _loading = true);

    final animals = await db.getAllAnimalsAsModels();
    animals.sort((a, b) => a.tag.compareTo(b.tag));

    final groups = await db.getAllGroups();
    groups.sort((a, b) => a.name.compareTo(b.name));

    setState(() {
      _allAnimals = animals;
      _groups = groups;
      _loading = false;
    });

    _applyFilters();
  }

  // ------------------------------------------------------------
  // APPLY FILTERS (SIMPLE + CLEAN)
  // ------------------------------------------------------------
  Future<void> _applyFilters() async {
    List<Animal> results = List.from(_allAnimals);

    bool isSold(Animal a) =>
        (a.notes ?? "").toLowerCase().contains("[sold]");

    bool isDead(Animal a) =>
        (a.notes ?? "").toLowerCase().contains("[dead]");

    // ------------------------------------------------------------
    // 1. FILTER BY SELECTED GROUP
    // ------------------------------------------------------------
    if (_selectedGroup != null) {
      final groupName = _selectedGroup!.name.toLowerCase();

      if (groupName == "sold") {
        results = results.where(isSold).toList();
      } else if (groupName == "dead") {
        results = results.where(isDead).toList();
      }
    } else {
      // ------------------------------------------------------------
      // 2. ACTIVE ANIMALS (DEFAULT)
      // ------------------------------------------------------------
      results = results.where((a) => !isSold(a) && !isDead(a)).toList();
    }

    // ------------------------------------------------------------
    // 3. SEARCH FILTER
    // ------------------------------------------------------------
    if (_searchQuery.isNotEmpty) {
      results = results.where((a) {
        final tag = a.tag.toLowerCase();
        final species = a.species.toLowerCase();
        return tag.contains(_searchQuery) || species.contains(_searchQuery);
      }).toList();
    }

    setState(() => _filteredAnimals = results);
  }

  // ------------------------------------------------------------
  // SEARCH BAR
  // ------------------------------------------------------------
  void _onSearchChanged(String value) {
    _searchQuery = value.toLowerCase();
    _applyFilters();
  }

  // ------------------------------------------------------------
  // BUILD UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Records")),
      body: Column(
        children: [
          _buildGroupDropdown(),
          _buildSearchBar(),
          Expanded(child: _buildAnimalList()),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // GROUP DROPDOWN
  // ------------------------------------------------------------
  Widget _buildGroupDropdown() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownButtonFormField<Group>(
        initialValue: _selectedGroup,
        decoration: const InputDecoration(
          labelText: "Filter by Group",
          border: OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem(
            value: null,
            child: Text("Active Animals"),
          ),
          ..._groups.where((g) =>
              g.name == "Sold" || g.name == "Dead").map((g) {
            return DropdownMenuItem(value: g, child: Text(g.name));
          }),
        ],
        onChanged: (g) {
          setState(() => _selectedGroup = g);
          _applyFilters();
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // SEARCH BAR
  // ------------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        onChanged: _onSearchChanged,
        decoration: const InputDecoration(
          labelText: "Search by tag or species",
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // ANIMAL LIST
  // ------------------------------------------------------------
  Widget _buildAnimalList() {
    if (_filteredAnimals.isEmpty) {
      return const Center(child: Text("No animals found"));
    }

    return ListView.builder(
      itemCount: _filteredAnimals.length,
      itemBuilder: (context, index) {
        final animal = _filteredAnimals[index];
        return _buildAnimalCard(animal);
      },
    );
  }

  // ------------------------------------------------------------
  // ANIMAL CARD
  // ------------------------------------------------------------
  Widget _buildAnimalCard(Animal a) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: a.photoPath != null && a.photoPath!.isNotEmpty
            ? CircleAvatar(backgroundImage: FileImage(File(a.photoPath!)))
            : const CircleAvatar(child: Icon(Icons.pets)),
        title: Text(a.tag),
        subtitle: Text("${a.species} • ${a.sex}"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final changed = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AnimalDetailScreen(
                animalId: a.id!,
                groupId: _selectedGroup?.id ?? 0,
              ),
            ),
          );

          if (changed == true) {
            await _loadInitialData();
          }
        },
      ),
    );
  }
}



