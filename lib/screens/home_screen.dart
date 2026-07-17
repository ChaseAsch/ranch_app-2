import 'package:flutter/material.dart';
import '../theme.dart';

// Screens
import 'add_animal_screen.dart';
import 'records_screen.dart';
import 'groups_screen.dart';
import 'settings_screen.dart';
import 'brand_info_tab.dart';
import 'action_launcher_screen.dart'; // <-- NEW IMPORT

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // ------------------------------------------------------------
  // QUICK ACTION TILE
  // ------------------------------------------------------------
  Widget _quickTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: RanchTheme.saddleBrownDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RanchTheme.borderColor),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION TITLE
  // ------------------------------------------------------------
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Ranch Ledger"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Quick Actions"),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _quickTile(
                  icon: Icons.add_circle_outline,
                  label: "Add Animal",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddAnimalScreen()),
                  ),
                ),
                _quickTile(
                  icon: Icons.list_alt,
                  label: "Records",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecordsScreen()),
                  ),
                ),
                _quickTile(
                  icon: Icons.group,
                  label: "Groups",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GroupsScreen()),
                  ),
                ),

                // ------------------------------------------------------------
                // NEW: Animal Actions (Vaccinations / Treatments / Weaning)
                // ------------------------------------------------------------
                _quickTile(
                  icon: Icons.medical_services,
                  label: "Animal Actions",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ActionLauncherScreen(),
                    ),
                  ),
                ),

                _quickTile(
                  icon: Icons.branding_watermark,
                  label: "Brand Info",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BrandInfoTab()),
                  ),
                ),
                _quickTile(
                  icon: Icons.settings,
                  label: "Settings",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
