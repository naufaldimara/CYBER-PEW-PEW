import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/chat_service.dart';
import 'chat_page.dart';

class UserChatPage extends StatefulWidget {
  final User currentUser;

  const UserChatPage({
    super.key,
    required this.currentUser,
  });

  @override
  State<UserChatPage> createState() => _UserChatPageState();
}

class _UserChatPageState extends State<UserChatPage> {
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    final adminUser = User(
      id: 'admin',
      email: 'admin@etelur.com',
      password: '',
      role: 'admin',
      name: 'Admin Support',
      phone: '081234567890',
    );

    return ChatPage(
      currentUser: widget.currentUser,
      otherUser: adminUser,
    );
  }
}
