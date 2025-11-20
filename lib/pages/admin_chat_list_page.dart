import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import 'chat_page.dart';

class AdminChatListPage extends StatefulWidget {
  const AdminChatListPage({super.key});

  @override
  State<AdminChatListPage> createState() => _AdminChatListPageState();
}

class _AdminChatListPageState extends State<AdminChatListPage> {
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();
  List<String> _userIds = [];
  Map<String, int> _unreadCounts = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChatUsers();
  }

  Future<void> _loadChatUsers() async {
    try {
      final userIds = await _chatService.getChatUsers();
      final unreadCounts = <String, int>{};

      for (final userId in userIds) {
        final count = await _chatService.getUnreadMessageCount('admin');
        unreadCounts[userId] = count;
      }

      setState(() {
        _userIds = userIds;
        _unreadCounts = unreadCounts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load chat users: $e')),
      );
    }
  }

  Future<User?> _getUserById(String userId) async {
    // In a real app, you'd have a user service to get user details
    // For now, we'll create a mock user
    return User(
      id: userId,
      email: 'user$userId@etelur.com',
      password: '',
      role: 'user',
      name: 'User $userId',
      phone: '08123456789$userId',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dukungan Chat Pelanggan'),
        backgroundColor: const Color(0xFFFFD700),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userIds.isEmpty
              ? const Center(
                  child: Text('No chat conversations yet'),
                )
              : ListView.builder(
                  itemCount: _userIds.length,
                  itemBuilder: (context, index) {
                    final userId = _userIds[index];
                    final unreadCount = _unreadCounts[userId] ?? 0;

                    return FutureBuilder<User?>(
                      future: _getUserById(userId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const ListTile(
                            title: Text('Loading...'),
                          );
                        }

                        final user = snapshot.data!;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFFFD700),
                            child: Text(
                              user.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(user.name),
                          subtitle: Text(user.email),
                          trailing: unreadCount > 0
                              ? Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    unreadCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                          onTap: () async {
                            final adminUser = User(
                              id: 'admin',
                              email: 'admin@etelur.com',
                              password: '',
                              role: 'admin',
                              name: 'Admin',
                              phone: '081234567890',
                            );

                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatPage(
                                  currentUser: adminUser,
                                  otherUser: user,
                                ),
                              ),
                            );
                            _loadChatUsers(); // Refresh unread counts
                          },
                        );
                      },
                    );
                  },
                ),
    );
  }
}
