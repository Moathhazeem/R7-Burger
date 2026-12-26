import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:r7_burger_mobile/main.dart';

void main() {
  testWidgets('R7BurgerApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: R7BurgerApp(),
      ),
    );

    expect(find.byType(R7BurgerApp), findsOneWidget);
  });
}
