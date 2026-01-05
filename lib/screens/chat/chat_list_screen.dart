import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/message_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final userId = authService.currentUser?.id;
    
    if (userId == null) {
      return const Center(child: Text('Please login to view chats'));
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: MessageService().getChatList(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No messages yet'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final chat = snapshot.data![index];
            final message = chat['message'];
            final otherUserId = chat['userId'];
            return FutureBuilder<Map<String, dynamic>>(
              future: _getUserInfo(otherUserId),
              builder: (context, userSnapshot) {
                final userName = userSnapshot.data?['name'] ?? 'User';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: userSnapshot.data?['profileImageUrl'] != null
                          ? NetworkImage(userSnapshot.data!['profileImageUrl'])
                          : null,
                      child: userSnapshot.data?['profileImageUrl'] == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(userName),
                    subtitle: Text(
                      message.content.length > 50
                          ? '${message.content.substring(0, 50)}...'
                          : message.content,
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            otherUserId: otherUserId,
                            otherUserName: userName,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>> _getUserInfo(String userId) async {
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('users').doc(userId).get();
    return doc.data() ?? {};
  }
}

