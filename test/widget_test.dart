import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/features/auth/login_page.dart';

void main() {
  testWidgets('AurqythGuard renders the secure sign-in screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: LoginPage())));
    expect(find.text('AURQYTH GUARD'), findsOneWidget);
    expect(find.text('Bring clarity to'), findsOneWidget);
    expect(find.text('Sign in securely'), findsOneWidget);
  });
}
