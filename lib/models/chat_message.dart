enum ChatMessageStatus { sent, delivered, read }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.isFromDoctor,
    this.status = ChatMessageStatus.sent,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isFromDoctor;
  final ChatMessageStatus status;

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? text,
    DateTime? timestamp,
    bool? isFromDoctor,
    ChatMessageStatus? status,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isFromDoctor: isFromDoctor ?? this.isFromDoctor,
      status: status ?? this.status,
    );
  }
}
