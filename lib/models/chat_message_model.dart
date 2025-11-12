class ChatMessage {
  late bool isMe; // Indicates if the message is from the user
  late String message; // The text message
  DateTime timestamp; // Timestamp for when the message was sent

  // Constructor
  ChatMessage({
    required this.isMe,
    required this.message,
    required this.timestamp,
  });

  // Factory constructor to create a ChatMessage object from JSON
  ChatMessage.fromJson(Map<String, dynamic> json)
      : isMe = json['is_me'],
        message = json['message'],
        timestamp = DateTime.parse(json['timestamp']);

  // Method to convert a ChatMessage object to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['is_me'] = isMe;
    data['message'] = message;
    data['timestamp'] = timestamp.toIso8601String();
    return data;
  }
}
