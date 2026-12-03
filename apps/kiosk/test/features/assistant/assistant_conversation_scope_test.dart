import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unihub_kiosk/features/assistant/presentation/assistant_conversation_scope.dart';
import 'package:unihub_kiosk/features/assistant/presentation/assistant_conversation_store.dart';

void main() {
  testWidgets('provides the same app-scoped conversation store', (
    WidgetTester tester,
  ) async {
    final store = AssistantConversationStore();
    AssistantConversationStore? provided;

    await tester.pumpWidget(
      AssistantConversationScope(
        store: store,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              provided = AssistantConversationScope.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(provided, same(store));
  });
}
