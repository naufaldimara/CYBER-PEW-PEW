import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';

class ChatService {
  static const String _messagesKey = 'chat_messages';

  Future<List<ChatMessage>> getMessages(String userId, String adminId) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getStringList(_messagesKey) ?? [];

    final messages = messagesJson
        .map((json) => ChatMessage.fromJson(jsonDecode(json)))
        .where((message) =>
            (message.senderId == userId && message.receiverId == adminId) ||
            (message.senderId == adminId && message.receiverId == userId))
        .toList();

    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  Future<void> sendMessage(ChatMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getStringList(_messagesKey) ?? [];

    messagesJson.add(jsonEncode(message.toJson()));
    await prefs.setStringList(_messagesKey, messagesJson);
  }

  Future<void> markMessagesAsRead(String senderId, String receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getStringList(_messagesKey) ?? [];

    final updatedMessages = messagesJson.map((json) {
      final message = ChatMessage.fromJson(jsonDecode(json));
      if (message.senderId == senderId && message.receiverId == receiverId && !message.isRead) {
        return jsonEncode(ChatMessage(
          id: message.id,
          senderId: message.senderId,
          senderName: message.senderName,
          receiverId: message.receiverId,
          message: message.message,
          timestamp: message.timestamp,
          isRead: true,
        ).toJson());
      }
      return json;
    }).toList();

    await prefs.setStringList(_messagesKey, updatedMessages);
  }

  Future<List<String>> getChatUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getStringList(_messagesKey) ?? [];

    final userIds = <String>{};
    for (final json in messagesJson) {
      final message = ChatMessage.fromJson(jsonDecode(json));
      userIds.add(message.senderId);
      userIds.add(message.receiverId);
    }

    return userIds.where((id) => id != 'admin').toList();
  }

  Future<int> getUnreadMessageCount(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getStringList(_messagesKey) ?? [];

    return messagesJson.where((json) {
      final message = ChatMessage.fromJson(jsonDecode(json));
      return message.receiverId == userId && !message.isRead;
    }).length;
  }
}
