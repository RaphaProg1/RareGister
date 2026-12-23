import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'languages.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key, this.next});
  final String? next;
  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  Locale? selected;
  bool initialized = false;
  bool saving = false;
  bool failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      final preference = ref.read(languagePreference);
      selected = preference == null
          ? Localizations.localeOf(context)
          : localeFor(preference);
      initialized = true;
    }
  }

  Future<void> confirm() async {
    if (saving) return;
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      await ref.read(languagePreference.notifier).select(selected);
      if (!mounted) return;
      final next = widget.next;
      if (next != null &&
          {'/login', '/register', '/onboarding'}
              .contains(Uri.tryParse(next)?.path)) {
        context.go(next);
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go('/settings');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = selected ??
        resolveLanguage(
            View.of(context).platformDispatcher.locales, languages.keys);
    return Localizations.override(
      context: context,
      locale: locale,
      child: Builder(builder: (context) {
        final l = context.l10n;
        Widget option(Locale? value, String label, Widget icon) {
          final active = selected == value;
          return Semantics(
              selected: active,
              child: ListTile(
                leading: SizedBox(width: 40, child: Center(child: icon)),
                title: Text(label),
                selected: active,
                trailing: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                        active ? Icons.check_circle : Icons.circle_outlined,
                        key: ValueKey(active))),
                onTap: saving ? null : () => setState(() => selected = value),
              ));
        }

        return Scaffold(
            appBar: AppBar(title: Text(l.language)),
            body: SafeArea(
                child: Column(children: [
              Expanded(
                  child: ListView(children: [
                option(null, l.systemLanguage, const Icon(Icons.language)),
                for (final entry in languages.entries)
                  option(
                      entry.key,
                      entry.value.$2,
                      ExcludeSemantics(
                          child: Text(entry.value.$1,
                              style: const TextStyle(fontSize: 24)))),
              ])),
              if (failed) Text(l.saveFailed),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                          onPressed: saving ? null : confirm,
                          child: Text(l.confirm)))),
            ])));
      }),
    );
  }
}
