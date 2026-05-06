import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:service_booking/core/theme.dart';

void main() {
  group('AppTheme', () {
    test('primary color is correct', () {
      expect(AppTheme.primary, const Color(0xFF5C6BC0));
    });

    test('error color is correct', () {
      expect(AppTheme.error, const Color(0xFFD32F2F));
    });

    test('lightTheme is not null', () {
      final theme = AppTheme.lightTheme;
      expect(theme, isNotNull);
      expect(theme.useMaterial3, true);
    });

    test('appBar theme has correct color', () {
      final theme = AppTheme.lightTheme;
      expect(theme.appBarTheme.backgroundColor, AppTheme.primary);
      expect(theme.appBarTheme.foregroundColor, Colors.white);
    });
  });

  group('Widget smoke test', () {
    testWidgets('MaterialApp builds without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Center(child: Text('ServiceBooking')),
          ),
        ),
      );
      expect(find.text('ServiceBooking'), findsOneWidget);
    });
  });
}
