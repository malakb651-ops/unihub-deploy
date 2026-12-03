import 'package:flutter_test/flutter_test.dart';
import 'package:unihub_kiosk/features/assistant/models/assistant_reply.dart';

void main() {
  group('AssistantReply structured contract', () {
    test('keeps text-only backend responses backward compatible', () {
      final reply = AssistantReply.fromJson({'reply': 'Hello from UniMind'});

      expect(reply.text, 'Hello from UniMind');
      expect(reply.suggestions, isEmpty);
      expect(reply.sources, isEmpty);
      expect(reply.steps, isEmpty);
      expect(reply.actions, isEmpty);
      expect(reply.locationId, isNull);
      expect(reply.status, isNull);
    });

    test('parses optional structured fields', () {
      final reply = AssistantReply.fromJson({
        'reply': 'Bring your student card.',
        'suggestions': ['Where do I go next?'],
        'sources': [
          {
            'title': 'Student Affairs Guide',
            'url': 'https://example.edu/guide',
            'updatedAt': '2026-11-01',
            'owner': 'Student Affairs',
          },
        ],
        'status': 'unsure',
        'actions': [
          {
            'labelAr': 'فتح المستندات',
            'labelEn': 'Open documents',
            'routeName': '/documents',
          },
        ],
        'steps': ['Open the kiosk menu', 'Choose Official Documents'],
        'locationId': 'student-affairs-office',
      });

      expect(reply.status, AssistantReplyStatus.unsure);
      expect(reply.suggestions, ['Where do I go next?']);
      expect(reply.sources.single.title, 'Student Affairs Guide');
      expect(reply.sources.single.owner, 'Student Affairs');
      expect(reply.actions.single.routeName, '/documents');
      expect(reply.steps, hasLength(2));
      expect(reply.locationId, 'student-affairs-office');
    });

    test('serializes the structured contract using API field names', () {
      const reply = AssistantReply(
        text: 'Not enough information.',
        status: AssistantReplyStatus.noAnswer,
        steps: ['Ask Student Affairs'],
      );

      final json = reply.toJson();

      expect(json['reply'], 'Not enough information.');
      expect(json['status'], 'no_answer');
      expect(json['steps'], ['Ask Student Affairs']);
    });
  });
}
