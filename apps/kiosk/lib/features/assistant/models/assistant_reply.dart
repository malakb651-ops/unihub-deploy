import 'campus_location.dart';

/// How confidently UniMind can answer based on the information it has.
enum AssistantReplyStatus { answered, unsure, noAnswer }

extension AssistantReplyStatusWireValue on AssistantReplyStatus {
  String get wireValue => switch (this) {
    AssistantReplyStatus.answered => 'answered',
    AssistantReplyStatus.unsure => 'unsure',
    AssistantReplyStatus.noAnswer => 'no_answer',
  };
}

AssistantReplyStatus? assistantReplyStatusFromWireValue(Object? value) {
  return switch (value?.toString().toLowerCase()) {
    'answered' => AssistantReplyStatus.answered,
    'unsure' => AssistantReplyStatus.unsure,
    'no_answer' => AssistantReplyStatus.noAnswer,
    'noanswer' => AssistantReplyStatus.noAnswer,
    _ => null,
  };
}

class AssistantSource {
  const AssistantSource({
    required this.title,
    this.url,
    this.updatedAt,
    this.owner,
  });

  final String title;
  final String? url;
  final String? updatedAt;
  final String? owner;

  factory AssistantSource.fromJson(Map<String, dynamic> json) {
    return AssistantSource(
      title: json['title']?.toString() ?? '',
      url: json['url']?.toString(),
      updatedAt:
          json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
      owner: json['owner']?.toString(),
    );
  }

  Map<String, Object?> toJson() => {
    'title': title,
    if (url != null) 'url': url,
    if (updatedAt != null) 'updatedAt': updatedAt,
    if (owner != null) 'owner': owner,
  };
}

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

  factory AssistantAction.fromJson(Map<String, dynamic> json) {
    return AssistantAction(
      labelAr: json['labelAr']?.toString() ?? '',
      labelEn: json['labelEn']?.toString() ?? '',
      routeName: json['routeName']?.toString() ?? '',
    );
  }

  Map<String, Object?> toJson() => {
    'labelAr': labelAr,
    'labelEn': labelEn,
    'routeName': routeName,
  };
}

/// Structured response contract shared by live and mock repositories.
/// Optional metadata keeps existing text-only responses backward compatible.
class AssistantReply {
  const AssistantReply({
    required this.text,
    this.suggestedLocation,
    this.clarificationOptions = const [],
    this.suggestedAction,
    this.suggestions = const [],
    this.sources = const [],
    this.status,
    this.actions = const [],
    this.steps = const [],
    this.locationId,
  });

  final String text;
  final CampusLocation? suggestedLocation;
  final List<String> clarificationOptions;
  final AssistantAction? suggestedAction;
  final List<String> suggestions;
  final List<AssistantSource> sources;
  final AssistantReplyStatus? status;
  final List<AssistantAction> actions;
  final List<String> steps;
  final String? locationId;

  factory AssistantReply.fromJson(
    Map<String, dynamic> json, {
    CampusLocation? suggestedLocation,
    List<String> clarificationOptions = const [],
    AssistantAction? suggestedAction,
  }) {
    List<String> stringsFrom(Object? value) {
      if (value is! List) return const [];
      return value
          .where((item) => item is String && item.trim().isNotEmpty)
          .map((item) => (item as String).trim())
          .toList(growable: false);
    }

    List<AssistantSource> sourcesFrom(Object? value) {
      if (value is! List) return const [];
      return value
          .whereType<Map>()
          .map(
            (item) => AssistantSource.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((source) => source.title.trim().isNotEmpty)
          .toList(growable: false);
    }

    List<AssistantAction> actionsFrom(Object? value) {
      if (value is! List) return const [];
      return value
          .whereType<Map>()
          .map(
            (item) => AssistantAction.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((action) => action.routeName.trim().isNotEmpty)
          .toList(growable: false);
    }

    return AssistantReply(
      text: json['reply']?.toString() ?? json['text']?.toString() ?? '',
      suggestedLocation: suggestedLocation,
      clarificationOptions: clarificationOptions,
      suggestedAction: suggestedAction,
      suggestions: stringsFrom(json['suggestions']),
      sources: sourcesFrom(json['sources']),
      status: assistantReplyStatusFromWireValue(json['status']),
      actions: actionsFrom(json['actions']),
      steps: stringsFrom(json['steps']),
      locationId:
          json['locationId']?.toString() ?? json['location_id']?.toString(),
    );
  }

  Map<String, Object?> toJson() => {
    'reply': text,
    'suggestions': suggestions,
    'sources': sources.map((source) => source.toJson()).toList(),
    if (status != null) 'status': status!.wireValue,
    'actions': actions.map((action) => action.toJson()).toList(),
    'steps': steps,
    if (locationId != null) 'locationId': locationId,
  };
}
