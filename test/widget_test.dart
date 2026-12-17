import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aurqythguard/app.dart';

void main() {
  testWidgets('AurqythGuard renders the splash route', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AurqythGuardApp()));
    await tester.pump();
    expect(find.text('AURQYTH GUARD'), findsOneWidget);
  });
}
