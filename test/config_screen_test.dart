import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/core/widgets/config_missing_screen.dart';

void main() {
  testWidgets('ConfigMissingScreen explains missing Supabase env', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ConfigMissingScreen()));

    expect(find.text('Configurar Supabase'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
    expect(find.textContaining('service_role'), findsOneWidget);
  });
}
