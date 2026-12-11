import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../documents/controllers/document_controller.dart';
import '../home/screens/home_screen.dart';
import '../library/screens/library_screen.dart';
import '../tools/screens/tools_screen.dart';
import '../settings/screens/settings_screen.dart';

/// Main navigation shell managing the four primary destinations:
/// Home, Library, Tools, and Settings.
/// Provides a shared DocumentController to keep document state synchronized.
class MainNavigationScreen extends StatefulWidget {
  final DocumentController? documentController;

  const MainNavigationScreen({
    super.key,
    this.documentController,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late final DocumentController _documentController;

  @override
  void initState() {
    super.initState();
    _documentController = widget.documentController ?? DocumentController();
  }

  @override
  void dispose() {
    // Only dispose if we created it
    if (widget.documentController == null) {
      _documentController.dispose();
    }
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        controller: _documentController,
        onSettingsPressed: () => _onDestinationSelected(3),
        onNavigateToLibrary: () => _onDestinationSelected(1),
      ),
      LibraryScreen(
        controller: _documentController,
        onSwitchToHome: () => _onDestinationSelected(0),
      ),
      const ToolsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_outlined),
              selectedIcon: Icon(Icons.folder_rounded),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Tools',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
