import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'back_to_feed_scope.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final index = switch (path) {
      '/explore' => 1,
      '/create' => 2,
      '/map' => 3,
      '/profile' => 4,
      _ => 0,
    };

    return BackToFeedScope(
      currentPath: path,
      child: Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) {
            final route = [
              '/feed',
              '/explore',
              '/create',
              '/map',
              '/profile',
            ][value];
            context.go(route);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dynamic_feed_outlined),
              selectedIcon: Icon(Icons.dynamic_feed),
              label: 'Feed',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Explorar',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_a_photo_outlined),
              selectedIcon: Icon(Icons.add_a_photo),
              label: 'Publicar',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Mapa',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
