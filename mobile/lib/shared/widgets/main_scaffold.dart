import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/locale/app_localizations.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  int _locationToIndex(String location) {
    if (location.startsWith('/events')) return 1;
    if (location.startsWith('/offers')) return 2;
    if (location.startsWith('/directory')) return 3;
    if (location.startsWith('/settings') || location.startsWith('/saved')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _locationToIndex(location),
        onTap: (index) {
          switch (index) {
            case 0: context.go('/');
            case 1: context.go('/events');
            case 2: context.go('/offers');
            case 3: context.go('/directory');
            case 4: context.go('/settings');
          }
        },
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: S.home),
          BottomNavigationBarItem(icon: const Icon(Icons.event), label: S.events),
          BottomNavigationBarItem(icon: const Icon(Icons.local_offer), label: S.offers),
          BottomNavigationBarItem(icon: const Icon(Icons.place), label: S.directory),
          BottomNavigationBarItem(icon: const Icon(Icons.settings), label: S.settings),
        ],
      ),
    );
  }
}
