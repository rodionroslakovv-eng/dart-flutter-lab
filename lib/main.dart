import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_settings.dart';
import 'screens/auth_page.dart';
import 'screens/cat_page.dart';
import 'screens/lessons_page.dart';
import 'screens/overview_page.dart';
import 'screens/registration_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  String? firebaseError;
  if (FirebaseSettings.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseSettings.options);
      firebaseReady = true;
    } catch (error) {
      firebaseError = error.toString();
    }
  }
  runApp(
    DartFlutterLab(firebaseReady: firebaseReady, firebaseError: firebaseError),
  );
}

class DartFlutterLab extends StatelessWidget {
  const DartFlutterLab({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
  });

  final bool firebaseReady;
  final String? firebaseError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6656D9),
      brightness: Brightness.dark,
      surface: const Color(0xFF111526),
    );
    return MaterialApp(
      title: 'Dart & Flutter Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        cardTheme: CardThemeData(
          color: const Color(0xFF181E32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
      home: LabShell(
        firebaseReady: firebaseReady,
        firebaseError: firebaseError,
      ),
    );
  }
}

class LabShell extends StatefulWidget {
  const LabShell({super.key, required this.firebaseReady, this.firebaseError});

  final bool firebaseReady;
  final String? firebaseError;

  @override
  State<LabShell> createState() => _LabShellState();
}

class _LabShellState extends State<LabShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      OverviewPage(onOpenSection: (value) => setState(() => index = value)),
      const LessonsPage(),
      const CatPage(),
      const RegistrationPage(),
      AuthPage(
        firebaseReady: widget.firebaseReady,
        firebaseError: widget.firebaseError,
      ),
    ];
    const destinations = <NavigationDestination>[
      NavigationDestination(
        icon: Icon(Icons.space_dashboard_outlined),
        selectedIcon: Icon(Icons.space_dashboard),
        label: 'Главная',
      ),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book),
        label: 'Курс',
      ),
      NavigationDestination(
        icon: Icon(Icons.pets_outlined),
        selectedIcon: Icon(Icons.pets),
        label: 'Кот',
      ),
      NavigationDestination(
        icon: Icon(Icons.edit_note_outlined),
        selectedIcon: Icon(Icons.edit_note),
        label: 'Форма',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Вход',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Dart & Flutter Lab',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '602 / 602',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: index,
                  extended: constraints.maxWidth >= 1050,
                  onDestinationSelected: (value) =>
                      setState(() => index = value),
                  destinations: destinations
                      .map(
                        (item) => NavigationRailDestination(
                          icon: item.icon,
                          selectedIcon: item.selectedIcon,
                          label: Text(item.label),
                        ),
                      )
                      .toList(),
                ),
              Expanded(
                child: IndexedStack(index: index, children: pages),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (value) =>
                      setState(() => index = value),
                  destinations: destinations,
                ),
        );
      },
    );
  }
}
