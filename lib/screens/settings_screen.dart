import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'brand_info_tab.dart';
import '../theme.dart';
import '../database/database_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Color _selectedColor = RanchTheme.saddleBrownDark;
  File? _backgroundImage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ------------------------------------------------------------
  // LOAD SETTINGS (SharedPreferences)
  // ------------------------------------------------------------
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedColor = prefs.getInt("theme_color");
    final bgPath = prefs.getString("background_image");

    if (savedColor != null) {
      _selectedColor = Color(savedColor);
    }

    if (bgPath != null && File(bgPath).existsSync()) {
      _backgroundImage = File(bgPath);
    }

    if (mounted) setState(() {});
  }

  // ------------------------------------------------------------
  // SAVE SETTINGS
  // ------------------------------------------------------------
  Future<void> _saveThemeColor(Color c) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt("theme_color", c.toARGB32());
  setState(() => _selectedColor = c);
}

  Future<void> _saveBackgroundImage(File f) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("background_image", f.path);
    setState(() => _backgroundImage = f);
  }

  Future<void> _resetTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("theme_color");
    await prefs.remove("background_image");

    setState(() {
      _selectedColor = RanchTheme.saddleBrownDark;
      _backgroundImage = null;
    });
  }

  // ------------------------------------------------------------
  // PICK BACKGROUND IMAGE
  // ------------------------------------------------------------
  Future<void> _pickBackgroundImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    final savedPath =
        await DatabaseHelper.instance.saveImage(File(picked.path));

    if (!mounted) return;

    _saveBackgroundImage(File(savedPath));
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ------------------------------------------------------------
          // APPEARANCE SECTION
          // ------------------------------------------------------------
          const Text(
            "Appearance",
            style: TextStyle(
              color: RanchTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // THEME COLOR PICKER
          ListTile(
            title: const Text(
              "Theme Color",
              style: TextStyle(color: RanchTheme.textPrimary),
            ),
            trailing: CircleAvatar(
              backgroundColor: _selectedColor,
            ),
            onTap: () async {
              final picked = await showDialog<Color>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Pick Theme Color"),
                  content: SingleChildScrollView(
                    child: Wrap(
                      spacing: 12,
                      children: [
                        Colors.brown.shade800,
                        Colors.brown.shade600,
                        Colors.brown.shade400,
                        Colors.orange.shade700,
                        Colors.green.shade700,
                        Colors.blueGrey.shade700,
                      ].map((c) {
                        return GestureDetector(
                          onTap: () => Navigator.pop(ctx, c),
                          child: CircleAvatar(backgroundColor: c),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              );

              if (picked != null) {
                _saveThemeColor(picked);
              }
            },
          ),

          const SizedBox(height: 16),

          // BACKGROUND IMAGE PICKER
          ListTile(
            title: const Text(
              "Background Image",
              style: TextStyle(color: RanchTheme.textPrimary),
            ),
            subtitle: Text(
              _backgroundImage == null
                  ? "No background selected"
                  : "Custom background set",
              style: const TextStyle(color: RanchTheme.textSecondary),
            ),
            trailing: const Icon(Icons.image),
            onTap: _pickBackgroundImage,
          ),

          const SizedBox(height: 16),

          // RESET THEME
          ListTile(
            title: const Text(
              "Reset Theme",
              style: TextStyle(color: Colors.redAccent),
            ),
            trailing: const Icon(Icons.refresh, color: Colors.redAccent),
            onTap: _resetTheme,
          ),

          const SizedBox(height: 32),

          // ------------------------------------------------------------
          // RANCH IDENTITY SECTION
          // ------------------------------------------------------------
          const Text(
            "Ranch Identity",
            style: TextStyle(
              color: RanchTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          ListTile(
            title: const Text(
              "Edit Ranch Identity",
              style: TextStyle(color: RanchTheme.textPrimary),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BrandInfoTab(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}