import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wacana_style_tools/main.dart';

void main() {
  testWidgets('app shows the main auth screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WacanaStyleToolsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Wacana Style Tools'), findsOneWidget);
  });
}
