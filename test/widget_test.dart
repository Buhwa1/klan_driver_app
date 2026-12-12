import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klan_driver_app/app/app.dart';

void main() {
  testWidgets('Klan Driver app launches successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KlanDriverApp(),
      ),
    );

    expect(find.text('Klan Driver'), findsOneWidget);
  });
}
