import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/sale.dart';
import '../models/animal.dart';
import '../theme.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final db = DatabaseHelper.instance;

  bool _loading = true;
  List<Sale> _sales = [];

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _loading = true);

    final sales = await db.getAllSales();

    if (!mounted) return;

    setState(() {
      _sales = sales;
      _loading = false;
    });
  }

  Future<Animal?> _loadAnimal(int id) async {
    return await db.getAnimalById(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sales"),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: RanchTheme.saddleBrownLight,
              ),
            )
          : _sales.isEmpty
              ? const Center(
                  child: Text(
                    "No sales recorded",
                    style: TextStyle(color: RanchTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  itemCount: _sales.length,
                  itemBuilder: (context, index) {
                    final sale = _sales[index];

                    return FutureBuilder<Animal?>(
                      future: _loadAnimal(sale.animalId),
                      builder: (context, snapshot) {
                        final animal = snapshot.data;

                        return ListTile(
                          title: Text(
                            animal?.tag ?? "Unknown Animal",
                            style: const TextStyle(
                              color: RanchTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            "${sale.buyer}\n${sale.date}",
                            style: const TextStyle(
                              color: RanchTheme.textSecondary,
                            ),
                          ),
                          isThreeLine: true,
                        );
                      },
                    );
                  },
                ),
    );
  }
}
