import 'campus_location.dart';

class AssistantReply {
  const AssistantReply({required this.text, this.suggestedLocation});

  final String text;
  final CampusLocation? suggestedLocation;
}
