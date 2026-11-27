class AssistantService {
  Future<String> sendMessage(String message) async {
    // Simulate waiting for an AI response.
    await Future.delayed(const Duration(seconds: 1));

    final question = message.toLowerCase().trim();

    if (question.contains('library')) {
      return 'You can ask the university staff about the library location and opening hours.';
    }

    if (question.contains('print')) {
      return 'You can use the PDF Printing service available in UniHub Kiosk.';
    }

    if (question.contains('registration')) {
      return 'For registration inquiries, please check with the Student Affairs department.';
    }

    if (question.contains('map') || question.contains('location')) {
      return 'I can help you with campus navigation. '
          'Please specify the building or location you need.';
    }

    if (question.contains('hello') || question.contains('hi')) {
      return 'Hello! Welcome to UniMind AI. '
          'How can I help you today?';
    }

    return 'Thanks for your question! '
        'Please provide more details so I can help you.';
  }
}
