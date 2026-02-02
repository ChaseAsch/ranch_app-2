import 'package:flutter/material.dart';
import 'database_helper.dart';

class CalfDetailScreen extends StatefulWidget {
  final Map<String, dynamic> calf;

  const CalfDetailScreen({super.key, required this.calf});

  @override
  State<CalfDetailScreen> createState() => _CalfDetailScreenState();
}

class _CalfDetailScreenState extends State<CalfDetailScreen> {
  List<Map<String, dynamic>> vaccinations = [];
  List<Map<String, dynamic>> treatments = [];
  List<Map<String, dynamic>> weaning = [];
  List<Map<String, dynamic>> sales = [];

  bool isLoading = true;

  bool vaccNewestFirst = true;
  bool treatNewestFirst = true;
  bool weanNewestFirst = true;
  bool saleNewestFirst = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final db = DatabaseHelper.instance;
    final calfId = widget.calf['id'] as int;

    final vaccList = await db.getVaccinations(calfId);
    final treatList = await db.getTreatments(calfId);
    final weanList = await db.getWeaning(calfId);
    final saleList = await db.getSales(calfId);

    setState(() {
      vaccinations = vaccList;
      treatments = treatList;
      weaning = weanList;
      sales = saleList;
      isLoading = false;
    });
  }

  Future<void> _deleteVaccination(int id) async {
    await DatabaseHelper.instance.deleteVaccination(id);
    await _loadAllData();
  }

  Future<void> _deleteTreatment(int id) async {
    await DatabaseHelper.instance.deleteTreatment(id);
    await _loadAllData();
  }

  Future<void> _deleteWeaning(int id) async {
    await DatabaseHelper.instance.deleteWeaning(id);
    await _loadAllData();
  }

  Future<void> _deleteSale(int id) async {
    await DatabaseHelper.instance.deleteSale(id);
    await _loadAllData();
  }

  List<Map<String, dynamic>> _sorted(
    List<Map<String, dynamic>> list,
    bool newestFirst,
  ) {
    final copy = [...list];
    copy.sort((a, b) {
      final da = (a['date'] ?? '').toString();
      final db = (b['date'] ?? '').toString();
      final cmp = da.compareTo(db);
      return newestFirst ? -cmp : cmp;
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final calf = widget.calf;

    return Scaffold(
      appBar: AppBar(title: Text('Calf ${calf['tag']}')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle('Calf Info'),
                _detailRow('Tag', calf['tag']),
                _detailRow('Sex', calf['sex']),
                _detailRow('Birth Date', calf['birth_date']),
                _detailRow('Birth Weight', calf['birth_weight']?.toString()),
                _detailRow('Color', calf['color']),
                _detailRow('Breed', calf['breed']),
                _detailRow('Pasture', calf['pasture']),
                _detailRow('Twin', calf['twin_flag'] == 1 ? 'Yes' : 'No'),
                _detailRow('Sire ID', calf['sire_id']),
                _detailRow('Dam ID', calf['dam_id']),
                _detailRow('AI or Natural', calf['ai_or_natural']),
                _detailRow('Notes', calf['notes']),
                const SizedBox(height: 24),

                // Vaccinations
                _sectionHeaderWithSort(
                  title: 'Vaccinations',
                  newestFirst: vaccNewestFirst,
                  onSortChanged: (val) {
                    setState(() => vaccNewestFirst = val);
                  },
                ),
                if (vaccinations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('No vaccinations recorded.'),
                  )
                else
                  ..._sorted(vaccinations, vaccNewestFirst).map((v) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(v['vaccine'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (v['date'] != null) Text('Date: ${v['date']}'),
                            if (v['dose'] != null &&
                                v['dose'].toString().isNotEmpty)
                              Text('Dose: ${v['dose']}'),
                            if (v['notes'] != null &&
                                v['notes'].toString().isNotEmpty)
                              Text('Notes: ${v['notes']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(
                            context,
                            'Delete this vaccination?',
                            () => _deleteVaccination(v['id'] as int),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                // Treatments
                _sectionHeaderWithSort(
                  title: 'Treatments',
                  newestFirst: treatNewestFirst,
                  onSortChanged: (val) {
                    setState(() => treatNewestFirst = val);
                  },
                ),
                if (treatments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('No treatments recorded.'),
                  )
                else
                  ..._sorted(treatments, treatNewestFirst).map((t) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(t['treatment'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (t['date'] != null) Text('Date: ${t['date']}'),
                            if (t['dose'] != null &&
                                t['dose'].toString().isNotEmpty)
                              Text('Dose: ${t['dose']}'),
                            if (t['notes'] != null &&
                                t['notes'].toString().isNotEmpty)
                              Text('Notes: ${t['notes']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(
                            context,
                            'Delete this treatment?',
                            () => _deleteTreatment(t['id'] as int),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                // Weaning
                _sectionHeaderWithSort(
                  title: 'Weaning',
                  newestFirst: weanNewestFirst,
                  onSortChanged: (val) {
                    setState(() => weanNewestFirst = val);
                  },
                ),
                if (weaning.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('No weaning records.'),
                  )
                else
                  ..._sorted(weaning, weanNewestFirst).map((w) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text('Weight: ${w['weight'] ?? ''}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (w['date'] != null) Text('Date: ${w['date']}'),
                            if (w['notes'] != null &&
                                w['notes'].toString().isNotEmpty)
                              Text('Notes: ${w['notes']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(
                            context,
                            'Delete this weaning record?',
                            () => _deleteWeaning(w['id'] as int),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                // Sales
                _sectionHeaderWithSort(
                  title: 'Sales',
                  newestFirst: saleNewestFirst,
                  onSortChanged: (val) {
                    setState(() => saleNewestFirst = val);
                  },
                ),
                if (sales.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('No sale records.'),
                  )
                else
                  ..._sorted(sales, saleNewestFirst).map((s) {
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text('Price: ${s['price'] ?? ''}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s['date'] != null) Text('Date: ${s['date']}'),
                            if (s['weight'] != null &&
                                s['weight'].toString().isNotEmpty)
                              Text('Weight: ${s['weight']}'),
                            if (s['buyer'] != null &&
                                s['buyer'].toString().isNotEmpty)
                              Text('Buyer: ${s['buyer']}'),
                            if (s['notes'] != null &&
                                s['notes'].toString().isNotEmpty)
                              Text('Notes: ${s['notes']}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(
                            context,
                            'Delete this sale record?',
                            () => _deleteSale(s['id'] as int),
                          ),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),

                // Placeholder for future Death Loss & extra Notes
                const Divider(),
                const SizedBox(height: 12),
                const Text(
                  'Death Loss & Extra Notes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'These will be added once death_loss and notes tables are created.',
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _detailRow(String label, String? value) {
    if (value == null || value.toString().isEmpty) {
  return const SizedBox.shrink();
}
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _sectionHeaderWithSort({
    required String title,
    required bool newestFirst,
    required ValueChanged<bool> onSortChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        PopupMenuButton<bool>(
          icon: const Icon(Icons.sort),
          onSelected: onSortChanged,
          itemBuilder: (context) => [
            const PopupMenuItem(value: true, child: Text('Newest first')),
            const PopupMenuItem(value: false, child: Text('Oldest first')),
          ],
        ),
      ],
    );
  }

  void _confirmDelete(
    BuildContext context,
    String message,
    Future<void> Function() onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await onConfirm();
            },
          ),
        ],
      ),
    );
  }
}
