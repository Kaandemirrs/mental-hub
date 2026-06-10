import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mental_sleep_hub/app/app.dart';

void main() {
  testWidgets('Uygulama açılış smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MentalSleepHubApp()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Mental-Sleep Hub'), findsOneWidget);
    expect(find.text('Tap to screen'), findsOneWidget);
  });
}
