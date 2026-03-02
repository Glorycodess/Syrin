import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:syrin/main.dart';

void main() {
  testWidgets('Syrin app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SyrinApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Syrin'), findsOneWidget);
  });
}
