import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driver_management/shared/widgets/empty_state.dart';

void main() {
  testWidgets('EmptyState renders message and subtitle',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            message: 'No jobs assigned',
            subtitle: 'Please check back later.',
            icon: Icons.work_outline,
          ),
        ),
      ),
    );

    expect(find.text('No jobs assigned'), findsOneWidget);
    expect(find.text('Please check back later.'), findsOneWidget);
    expect(find.byIcon(Icons.work_outline), findsOneWidget);
  });
}
