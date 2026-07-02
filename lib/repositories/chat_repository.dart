// BACKEND SWAP: When NestJS backend is ready, create
// ApiChatRepository implementing ChatRepository,
// inject it instead of LocalChatRepository, and
// no other file needs to change.

import '../models/chat_message.dart';

abstract class ChatRepository {
  Future<List<ChatMessage>> getMessages(String doctorId);

  Future<ChatMessage> sendMessage(String doctorId, ChatMessage message);
}
