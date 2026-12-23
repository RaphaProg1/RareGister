import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return BackToFeedScope(
      currentPath: path,
      child: Scaffold(
        body: child,
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: colors.outlineVariant.withValues(alpha: .55)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .10), blurRadius: 18, offset: const Offset(0, 5))],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              child: Row(
                children: List.generate(5, (value) {
                  final labels = [context.l10n.feed, context.l10n.explore,
                    context.l10n.publish, context.l10n.map, context.l10n.profile];
                  const icons = [Icons.home_outlined, Icons.search_rounded,
                    Icons.add_rounded, Icons.map_outlined, Icons.person_outline_rounded];
                  final selected = index == value;
                  return Expanded(
                    child: Semantics(
                      selected: selected, button: true, label: labels[value],
                      child: Tooltip(
                        message: labels[value],
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.go(['/feed', '/explore', '/create', '/map', '/profile'][value]);
                          },
                          child: SizedBox(
                            height: 52,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: selected ? colors.primary.withValues(alpha: .13) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(icons[value], size: 24,
                                  color: selected ? colors.primary : colors.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
