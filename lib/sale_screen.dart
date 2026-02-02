import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'input_formatters.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Map<String, dynamic>> _allCalves = [];
  List<Map<String, dynamic>> _filteredCalves = [];
  List<Map<String, dynamic>> _groups = [];

  String _sortOrder = 'asc';
  int? _selectedGroupId;

  final TextEditingController _startTagController = TextEditingController();
  final TextEditingController _endTagController = TextEditingController();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _buyerController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _weightUnit = 'lbs';

  @override
  void initState() {
    super.initState();
    _loadCalves();
    _loadGroups();
  }

  Future<void> _loadCalves() async {
    final calves = await _db.getAllCalves();
    if (!mounted) return;
    setState(() {
      _allCalves = calves;
      _applyFilters();
    });
  }

  Future<void> _loadGroups() async {
    final groups = await _db.getAllGroups();
    if (!mounted) return;
    setState(() {
      _groups = groups;
    });
  }

  Future<void> _applyFilters() async {
    List<Map<String, dynamic>> result = List.from(_allCalves);

    result.sort((a, b) =>
        _sortOrder == 'asc' ? a['tag'].compareTo(b['tag']) : b['tag'].compareTo(a['tag']));

    if (_selectedGroupId != null) {
      final members = await _db.getGroupMembers(_selectedGroupId!);
      final ids = members.map((m) => m['calf_id']).toSet();
      result = result.where((calf) => ids.contains(calf['id'])).toList();
    }

    final startTag = int.tryParse(_startTagController.text);
    final endTag = int.tryParse(_endTagController.text);

    if (startTag != null && endTag != null) {
      result = result.where((calf) {
        final tag = int.tryParse(calf['tag'].toString()) ?? 0;
        return tag >= startTag && tag <= endTag;
      }).toList();
    }

    if (!mounted) return;
    setState(() {
      _filteredCalves = result;
    });
  }

  Future<void> _saveSale() async {
    if (_filteredCalves.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No calves match the selected filters.')),
      );
      return;
    }

    final date = _dateController.text.trim();
    final buyer = _buyerController.text.trim();
    final price = _priceController.text.trim();
    final weight = _weightController.text.trim();
    final notes = _notesController.text.trim();

    if (date.isEmpty || price.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Date and price are required.')),
      );
      return;
    }

    for (final calf in _filteredCalves) {
      await _db.insertSale({
        'calf_id': calf['id'],
        'date': date,
        'buyer': buyer,
        'price': price,
        'weight': weight,
        'unit': _weightUnit,
        'notes': notes,
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sale saved for ${_filteredCalves.length} calves.')),
    );

    _dateController.clear();
    _buyerController.clear();
    _priceController.clear();
    _weightController.clear();
    _notesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Sort by Tag:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _sortOrder,
                  items: const [
                    DropdownMenuItem(value: 'asc', child: Text('Ascending')),
                    DropdownMenuItem(value: 'desc', child: Text('Descending')),
                  ],
                  onChanged: (value) {
                    setState(() => _sortOrder = value!);
                    _applyFilters();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const Text('Group:'),
                const SizedBox(width: 12),
                DropdownButton<int?>(
                  value: _selectedGroupId,
                  hint: const Text('None'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('None')),
                    ..._groups.map(
                      (g) => DropdownMenuItem<int>(
                        value: g['id'],
                        child: Text(g['name']),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedGroupId = value);
                    _applyFilters();
                  },
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/groups'),
                  child: const Text('Create Group'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ExpansionTile(
              title: const Text('Select by Range'),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _startTagController,
                        decoration: const InputDecoration(labelText: 'Start Tag'),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _applyFilters(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _endTagController,
                        decoration: const InputDecoration(labelText: 'End Tag'),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _applyFilters(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              'Matching Calves (${_filteredCalves.length}):',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                itemCount: _filteredCalves.length,
                itemBuilder: (context, index) {
                  final calf = _filteredCalves[index];
                  return ListTile(
                    title: Text('Tag: ${calf['tag']}'),
                    subtitle: Text('Sex: ${calf['sex']}'),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            TextField(
              controller: _dateController,
              decoration: const InputDecoration(labelText: 'Date (MM/DD/YYYY)'),
              keyboardType: TextInputType.number,
              inputFormatters: [DateInputFormatter()],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _buyerController,
              decoration: const InputDecoration(labelText: 'Buyer'),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
              inputFormatters: [DollarInputFormatter()],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    decoration: const InputDecoration(labelText: 'Weight'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _weightUnit,
                  items: const [
                    DropdownMenuItem(value: 'lbs', child: Text('lbs')),
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                  ],
                  onChanged: (value) {
                    setState(() => _weightUnit = value!);
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 2,
            ),

            const SizedBox(height: 24),

            Center(
              child: ElevatedButton(
                onPressed: _saveSale,
                child: const Text('Save Sale'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
