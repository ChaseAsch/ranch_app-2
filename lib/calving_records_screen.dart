import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'calf_detail_screen.dart';

class CalvingRecordsScreen extends StatefulWidget {
  const CalvingRecordsScreen({super.key});

  @override
  State<CalvingRecordsScreen> createState() => _CalvingRecordsScreenState();
}

class _CalvingRecordsScreenState extends State<CalvingRecordsScreen> {
  List<Map<String, dynamic>> calves = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCalves();
  }

  Future<void> _loadCalves() async {
    final data = await DatabaseHelper.instance.getAllCalves();
    setState(() {
      calves = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calving Records'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : calves.isEmpty
              ? const Center(
                  child: Text(
                    'No calves recorded yet.',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: calves.length,
                  itemBuilder: (context, index) {
                    final calf = calves[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(
                          'Tag: ${calf['tag']}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (calf['sex'] != null)
                              Text('Sex: ${calf['sex']}'),
                            if (calf['birth_date'] != null &&
                                calf['birth_date'].toString().isNotEmpty)
                              Text('Birth Date: ${calf['birth_date']}'),
                            if (calf['pasture'] != null &&
                                calf['pasture'].toString().isNotEmpty)
                              Text('Pasture: ${calf['pasture']}'),
                            if (calf['twin_flag'] == 1)
                              const Text(
                                'Twin',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CalfDetailScreen(calf: calf),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/addCalf');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}


