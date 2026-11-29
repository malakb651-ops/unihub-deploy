import 'campus_location.dart';

class AssistantAction {
  const AssistantAction({
    required this.labelAr,
    required this.labelEn,
    required this.routeName,
  });

  final String labelAr;
  final String labelEn;
  final String routeName;

  String label({required bool isArabic}) => isArabic ? labelAr : labelEn;
}

class AssistantReply {
  const AssistantReply({
    required this.text,
    this.suggestedLocation,
    this.clarificationOptions = const [],
    this.suggestedAction,
  });

  final String text;
  final CampusLocation? suggestedLocation;
  final List<String> clarificationOptions;
  final AssistantAction? suggestedAction;
}
