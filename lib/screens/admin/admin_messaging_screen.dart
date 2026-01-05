import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/message_service.dart';
import '../chat/chat_screen.dart';

class AdminMessagingScreen extends StatelessWidget {
  const AdminMessagingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final adminId = authService.currentUser!.id;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminBroadcastScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.broadcast_on_personal),
              label: const Text('Send Message to All Lawyers'),
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: MessageService().getChatList(adminId),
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
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _getUserInfo(String userId) async {
    final firestore = FirebaseFirestore.instance;
    final doc = await firestore.collection('users').doc(userId).get();
    return doc.data() ?? {};
  }
}

class AdminBroadcastScreen extends StatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  State<AdminBroadcastScreen> createState() => _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends State<AdminBroadcastScreen> {
  final _messageController = TextEditingController();
  final _messageService = MessageService();
  bool _isLoading = false;
  String _messageType = 'text';
  String? _filePath;
  String? _fileName;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    // File picking logic would go here
    // For now, this is a placeholder
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty && _messageType == 'text') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a message')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    final error = await _messageService.sendMessageToAllLawyers(
      adminId: authService.currentUser!.id,
      content: _messageController.text,
      messageType: _messageType,
      file: _filePath != null ? File(_filePath!) : null,
      fileName: _fileName,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent to all lawyers!')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Broadcast Message')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _messageType,
              decoration: const InputDecoration(labelText: 'Message Type'),
              items: const [
                DropdownMenuItem(value: 'text', child: Text('Text')),
                DropdownMenuItem(value: 'image', child: Text('Image')),
                DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                DropdownMenuItem(value: 'video', child: Text('Video')),
              ],
              onChanged: (value) => setState(() => _messageType = value!),
            ),
            const SizedBox(height: 16),
            if (_messageType != 'text')
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(_fileName ?? 'Select File'),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _sendMessage,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send to All Lawyers'),
            ),
          ],
        ),
      ),
    );
  }
}

