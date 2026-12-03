import 'package:material_ui/material_ui.dart';

import 'assistant_conversation_store.dart';

class AssistantConversationScope extends InheritedWidget {
  const AssistantConversationScope({
    super.key,
    required this.store,
    required super.child,
  });

  final AssistantConversationStore store;

  static AssistantConversationStore of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AssistantConversationScope>();
    assert(scope != null, 'AssistantConversationScope was not found.');
    return scope!.store;
  }

  @override
  bool updateShouldNotify(AssistantConversationScope oldWidget) =>
      !identical(store, oldWidget.store);
}
