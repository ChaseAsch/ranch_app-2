import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'add_calf_screen.dart';
import 'calving_records_screen.dart';
import 'vaccinations_screen.dart';
import 'treatments_screen.dart';
import 'weaning_screen.dart';
import 'sale_screen.dart';
import 'group_screen.dart';   // ⭐ REQUIRED

void main() {
  runApp(const RanchManagementApp());
}

class RanchManagementApp extends StatelessWidget {
  const RanchManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ranch Management',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/addCalf': (context) => const AddCalfScreen(),
        '/calvingRecords': (context) => const CalvingRecordsScreen(),
        '/vaccinations': (context) => const VaccinationsScreen(),
        '/treatments': (context) => const TreatmentsScreen(),
        '/weaningRecords': (context) => const WeaningScreen(),
        '/saleRecords': (context) => const SalesScreen(),
        '/groups': (context) => const GroupScreen(),   // ⭐ REQUIRED
      },
    );
  }
}