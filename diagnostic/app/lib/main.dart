import 'package:flutter/material.dart';

import 'services/maintenance_service.dart';
import 'services/reminder_service.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_page.dart';
import 'screens/diagnostic_list_page.dart';
import 'screens/chatbot_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await ReminderService.instance.init();
    await ReminderService.instance.rescheduleAll();
    await MaintenanceService.instance.migrerAnciennesDonnees();
    await MaintenanceService.instance.verifier();
  } catch (e) {
    // Les notifications ne doivent pas empêcher
    // l'application de démarrer.
  }

  runApp(const CarCareApp());
}

class CarCareApp extends StatelessWidget {
  const CarCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Care',
      debugShowCheckedModeBanner: false,

      // Thème Neon
      theme: neonTheme(),

      // Fond dégradé Neon
      builder: neonBackground,

      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // Change à chaque visite : l'accueil et la liste relisent la base.
  // L'assistant garde sa conversation.
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardPage(key: ValueKey('accueil$_version')),
          DiagnosticListPage(key: ValueKey('liste$_version')),
          const ChatbotPage(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,

        onDestinationSelected: (i) {
          setState(() {
            _index = i;
            if (i != 2) _version++;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),

          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Diagnostics',
          ),

          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'Assistant',
          ),
        ],
      ),
    );
  }
}
