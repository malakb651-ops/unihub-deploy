import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unihub_kiosk/shared/widgets/app_text_field.dart';

void main() {
  group('AppTextField', () {
    testWidgets('displays label and receives text input', (
      WidgetTester tester,
    ) async {
      String? enteredValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              label: 'Student ID',
              hintText: 'Enter your ID',
              onChanged: (value) {
                enteredValue = value;
              },
            ),
          ),
        ),
      );

      expect(find.text('Student ID'), findsOneWidget);
      expect(find.text('Enter your ID'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '12345');

      expect(enteredValue, '12345');
    });

    testWidgets('validates required input', (WidgetTester tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    label: 'Student ID',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Student ID is required';
                      }
                      return null;
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      formKey.currentState!.validate();
                    },
                    child: const Text('Validate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Validate'));
      await tester.pump();

      expect(find.text('Student ID is required'), findsOneWidget);
    });

    testWidgets('supports disabled state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(label: 'Student ID', enabled: false),
          ),
        ),
      );

      final field = tester.widget<TextFormField>(find.byType(TextFormField));

      expect(field.enabled, isFalse);
    });
  });
}
