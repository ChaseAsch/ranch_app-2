import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ranch Management'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _homeButton(
            context: context,
            label: 'Add Calf',
            icon: Icons.add,
            routeName: '/addCalf',
          ),
          _homeButton(
            context: context,
            label: 'Calving Records',
            icon: Icons.list,
            routeName: '/calvingRecords',
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _homeButton(
            context: context,
            label: 'Vaccinations',
            icon: Icons.vaccines,
            routeName: '/vaccinations',
          ),
          _homeButton(
            context: context,
            label: 'Treatments',
            icon: Icons.medical_services,
            routeName: '/treatments',
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _homeButton(
            context: context,
            label: 'Weaning',
            icon: Icons.agriculture,
            routeName: '/weaningRecords',
          ),
          _homeButton(
            context: context,
            label: 'Sales',
            icon: Icons.sell,
            routeName: '/saleRecords',
          ),
        ],
      ),
    );
  }

  Widget _homeButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required String routeName,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, style: const TextStyle(fontSize: 18)),
        ),
        onPressed: () {
          Navigator.pushNamed(context, routeName);
        },
      ),
    );
  }
}
