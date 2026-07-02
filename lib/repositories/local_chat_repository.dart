// BACKEND SWAP: When NestJS backend is ready, create
// ApiChatRepository implementing ChatRepository,
// inject it instead of LocalChatRepository, and
// no other file needs to change.

import '../models/chat_message.dart';
import 'chat_repository.dart';

class LocalChatRepository implements ChatRepository {
  static final Map<String, List<ChatMessage>> _messagesByDoctor = {};

  List<ChatMessage> _thread(String doctorId) {
    return _messagesByDoctor.putIfAbsent(doctorId, () => _seedMessages());
  }

  List<ChatMessage> _seedMessages() {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: 'seed-1',
        senderId: 'doctor',
        text: 'Hello! How can I help you today?',
        timestamp: now.subtract(const Duration(minutes: 12)),
        isFromDoctor: true,
        status: ChatMessageStatus.read,
      ),
      ChatMessage(
        id: 'seed-2',
        senderId: 'doctor',
        text:
            'Please share your symptoms or attach any reports if available.',
        timestamp: now.subtract(const Duration(minutes: 11)),
        isFromDoctor: true,
        status: ChatMessageStatus.read,
      ),
      ChatMessage(
        id: 'seed-3',
        senderId: 'doctor',
        text: 'I typically reply within a few minutes during clinic hours.',
        timestamp: now.subtract(const Duration(minutes: 10)),
        isFromDoctor: true,
        status: ChatMessageStatus.read,
      ),
    ];
  }

  @override
  Future<List<ChatMessage>> getMessages(String doctorId) async {
    return List<ChatMessage>.from(_thread(doctorId));
  }

  @override
  Future<ChatMessage> sendMessage(
    String doctorId,
    ChatMessage message,
  ) async {
    _thread(doctorId).add(message);
    return message;
  }

  Future<ChatMessage> addDoctorReply({
    required String doctorId,
    required String text,
  }) async {
    final message = ChatMessage(
      id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'doctor',
      text: text,
      timestamp: DateTime.now(),
      isFromDoctor: true,
      status: ChatMessageStatus.delivered,
    );
    _thread(doctorId).add(message);
    return message;
  }
}
