class MessageModel {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String> sources;

  MessageModel({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.sources = const [],
  });

  // Helper factory to handle JSON conversions
  factory MessageModel.fromJson(Map<String, dynamic> json, bool isUser) {
    return MessageModel(
      text: json['response'] ?? json['message'] ?? '',
      isUser: isUser,
      timestamp: DateTime.now(),
      sources: json['sources'] != null ? List<String>.from(json['sources']) : const [],
    );
  }
}
