import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:unihub_kiosk/features/assistant/data/repositories/assistant_repository.dart';
import 'package:unihub_kiosk/features/assistant/data/services/connectivity_monitor.dart';
import 'package:unihub_kiosk/features/assistant/data/services/voice_service.dart';
import 'package:unihub_kiosk/features/assistant/models/assistant_reply.dart';
import 'package:unihub_kiosk/features/assistant/models/conversation_turn.dart';
import 'package:unihub_kiosk/features/assistant/presentation/assistant_controller.dart';
import 'package:unihub_kiosk/features/assistant/presentation/assistant_conversation_store.dart';

void main() {
  group('AssistantController', () {
    test(
      'new student session resets language and clears prior conversation',
      () async {
        final store = AssistantConversationStore()..languageIsArabic = false;
        final controller = AssistantController(
          repository: _ImmediateAssistantRepository(),
          voiceService: _FakeVoiceService(),
          conversationStore: store,
          connectivityMonitor: ConnectivityMonitor(
            host: '127.0.0.1',
            interval: const Duration(hours: 1),
          ),
        );
        addTearDown(controller.dispose);

        controller.resetForNewSession();

        expect(controller.isArabic, isTrue);
        expect(store.languageIsArabic, isTrue);
        expect(controller.messages, hasLength(1));
        expect(controller.messages.single.text, controller.strings.greeting);
      },
    );

    test(
      'Stop Generation cancels the request and ignores a late reply',
      () async {
        final repository = _PendingAssistantRepository();
        final store = AssistantConversationStore();
        final controller = AssistantController(
          repository: repository,
          voiceService: _FakeVoiceService(),
          conversationStore: store,
          connectivityMonitor: ConnectivityMonitor(
            host: '127.0.0.1',
            interval: const Duration(hours: 1),
          ),
        );
        addTearDown(controller.dispose);

        final send = controller.sendTextMessage('Where is the library?');
        await repository.started.future.timeout(const Duration(seconds: 4));
        expect(repository.requestStarted, isTrue);
        expect(controller.isLoading, isTrue);

        controller.stopGeneration();
        expect(repository.cancelCalled, isTrue);
        expect(controller.isLoading, isFalse);
        expect(controller.canRetry, isTrue);

        repository.pending.complete(
          const AssistantReply(text: 'Late response'),
        );
        await send;

        final conversationText = controller.messages.map(
          (message) => message.text,
        );
        expect(conversationText, isNot(contains('Late response')));
        expect(
          conversationText,
          contains(controller.strings.generationStoppedText),
        );
      },
    );
  });
}

class _PendingAssistantRepository
    implements AssistantRepository, CancellableAssistantRepository {
  final Completer<AssistantReply> pending = Completer<AssistantReply>();
  final Completer<void> started = Completer<void>();
  bool requestStarted = false;
  bool cancelCalled = false;

  @override
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  }) {
    requestStarted = true;
    if (!started.isCompleted) started.complete();
    return pending.future;
  }

  @override
  void cancelPendingRequest() {
    cancelCalled = true;
  }
}

class _FakeVoiceService implements VoiceService {
  @override
  Future<String> listen({bool isArabic = true}) async => '';

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> prepareSpeech(String text) async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stopSpeaking() async {}

  @override
  void clearSpeechCache() {}
}

class _ImmediateAssistantRepository implements AssistantRepository {
  @override
  Future<AssistantReply> sendMessage(
    String message, {
    List<ConversationTurn> history = const [],
  }) async => const AssistantReply(text: 'Test reply');
}
