import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fien/main.dart';

void main() {
  testWidgets('F!en app starts successfully', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FienApp()));

    expect(find.byType(FienApp), findsOneWidget);
  });
}
