import 'package:flutter/material.dart';
import 'package:ranch_app/theme.dart';

// Screens (absolute imports prevent ambiguous_import errors)
import 'package:ranch_app/screens/home_screen.dart';
import 'package:ranch_app/screens/add_animal_screen.dart';
import 'package:ranch_app/screens/records_screen.dart';
import 'package:ranch_app/screens/sales_screen.dart';
import 'package:ranch_app/screens/groups_screen.dart';
import 'package:ranch_app/screens/settings_screen.dart';
import 'package:ranch_app/screens/action_launcher_screen.dart';

// ⭐ REQUIRED for booster notifications
import 'package:ranch_app/services/booster_notification_scheduler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⭐ Initialize notifications + timezone database
  await BoosterNotificationScheduler.init();

  // Default theme color
  final initialColor = RanchTheme.saddleBrownDark;

  runApp(RanchLedgerApp(initialColor: initialColor));
}

class RanchLedgerApp extends StatefulWidget {
  final Color initialColor;

  const RanchLedgerApp({super.key, required this.initialColor});

  @override
  State<RanchLedgerApp> createState() => _RanchLedgerAppState();
}

class _RanchLedgerAppState extends State<RanchLedgerApp> {
  late ValueNotifier<Color> themeColor;

  @override
  void initState() {
    super.initState();
    themeColor = ValueNotifier(widget.initialColor);
    RanchTheme.dynamicPrimary = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: themeColor,
      builder: (context, color, _) {
        // Update theme globally
        RanchTheme.dynamicPrimary = color;

        return MaterialApp(
          title: 'Ranch Ledger',
          debugShowCheckedModeBanner: false,

          // Dynamic theme
          theme: RanchTheme.theme,

          // Home
          home: const HomeScreen(),

          // Routes (only screens that use named routes)
          routes: {
            '/add': (_) => const AddAnimalScreen(),
            '/records': (_) => const RecordsScreen(),
            '/sales': (_) => const SalesScreen(),
            '/groups': (_) => const GroupsScreen(),
            '/settings': (_) => const SettingsScreen(),

            // Animal Actions launcher
            '/actions': (_) => const ActionLauncherScreen(),
          },
        );
      },
    );
  }
}
