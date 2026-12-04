import 'package:flutter/material.dart';

import '../app.dart';
import '../l10n/app_strings.dart';
import 'events_screen.dart';
import 'bookings_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({required this.appState, super.key});

  final TuniVibeState appState;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        appState: widget.appState,
        onBrowseEvents: () => setState(() => _selectedIndex = 1),
        onOpenProfile: () => setState(() => _selectedIndex = 4),
        onOpenTickets: () => setState(() => _selectedIndex = 3),
      ),
      EventsScreen(appState: widget.appState),
      FavoritesScreen(appState: widget.appState),
      BookingsScreen(
        appState: widget.appState,
        onExplore: () => setState(() => _selectedIndex = 1),
      ),
      ProfileScreen(appState: widget.appState),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFF7F3EC),
          height: 72,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: context.tr('home'),
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: context.tr('exploreTab'),
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border_rounded),
              selectedIcon: Icon(Icons.favorite_rounded),
              label: context.tr('myFavorites'),
            ),
            NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number_rounded),
              label: context.tr('myTickets'),
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: context.tr('myProfile'),
            ),
          ],
        ),
      ),
    );
  }
}
