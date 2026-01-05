import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/message_model.dart';
import 'notification_service.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Stream<List<MessageModel>> getMessages(String userId, String otherUserId) {
    // Create a chatId by sorting the userIds to have a consistent identifier
    final chatId = [userId, otherUserId]..sort();
    final chatKey = '${chatId[0]}_${chatId[1]}';
    
    return _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatKey)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data()))
            .toList());
  }

  Future<String?> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required String messageType,
    File? file,
    String? fileName,
  }) async {
    try {
      String? fileUrl;
      
      if (file != null) {
        final ref = _storage.ref().child('messages/${DateTime.now().millisecondsSinceEpoch}_$fileName');
        await ref.putFile(file);
        fileUrl = await ref.getDownloadURL();
      }

      // Create a chatId by sorting the userIds to have a consistent identifier
      final chatId = [senderId, receiverId]..sort();
      final chatKey = '${chatId[0]}_${chatId[1]}';
      
      final message = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        messageType: messageType,
        fileUrl: fileUrl,
        fileName: fileName,
        timestamp: DateTime.now(),
      );

      final messageData = message.toMap();
      messageData['chatId'] = chatKey; // Add chatId for easier querying

      await _firestore.collection('messages').doc(message.id).set(messageData);

      // Create notification
      await NotificationService.createNotification(
        userId: receiverId,
        title: 'New Message',
        body: messageType == 'text' ? content : 'You received a $messageType',
        type: 'message',
        relatedId: message.id,
      );

      return null;
    } catch (e) {
      return 'Error sending message: $e';
    }
  }

  Future<void> markAsRead(String messageId) async {
    await _firestore.collection('messages').doc(messageId).update({'isRead': true});
  }

  Future<String?> sendMessageToAllLawyers({
    required String adminId,
    required String content,
    required String messageType,
    File? file,
    String? fileName,
  }) async {
    try {
      final lawyersSnapshot = await _firestore.collection('users')
          .where('userType', isEqualTo: 'lawyer')
          .get();

      String? fileUrl;
      if (file != null) {
        final ref = _storage.ref().child('messages/${DateTime.now().millisecondsSinceEpoch}_$fileName');
        await ref.putFile(file);
        fileUrl = await ref.getDownloadURL();
      }

      final batch = _firestore.batch();
      final timestamp = DateTime.now();

      for (var lawyerDoc in lawyersSnapshot.docs) {
        // Create a chatId by sorting the userIds
        final chatId = [adminId, lawyerDoc.id]..sort();
        final chatKey = '${chatId[0]}_${chatId[1]}';
        
        final message = MessageModel(
          id: '${timestamp.millisecondsSinceEpoch}_${lawyerDoc.id}',
          senderId: adminId,
          receiverId: lawyerDoc.id,
          content: content,
          messageType: messageType,
          fileUrl: fileUrl,
          fileName: fileName,
          timestamp: timestamp,
        );

        final messageData = message.toMap();
        messageData['chatId'] = chatKey; // Add chatId for easier querying

        batch.set(_firestore.collection('messages').doc(message.id), messageData);

        // Create notification for each lawyer
        await NotificationService.createNotification(
          userId: lawyerDoc.id,
          title: 'Message from Admin',
          body: messageType == 'text' ? content : 'You received a $messageType from admin',
          type: 'message',
          relatedId: message.id,
        );
      }

      await batch.commit();
      return null;
    } catch (e) {
      return 'Error sending message to all lawyers: $e';
    }
  }

  /// Get chat list for a user (shows all conversations)
  /// This returns both sent and received message threads
  Stream<List<Map<String, dynamic>>> getChatList(String userId) {
    // Query messages where user is either sender or receiver
    // We use the chatId field which contains both user IDs
    return _firestore
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      final Map<String, MessageModel> latestMessages = {};
      
      for (var doc in snapshot.docs) {
        final message = MessageModel.fromMap(doc.data());
        
        // Only include messages where the current user is involved
        if (message.senderId != userId && message.receiverId != userId) {
          continue;
        }
        
        // Determine the other user in the conversation
        final otherUserId = message.senderId == userId 
            ? message.receiverId 
            : message.senderId;
        
        // Keep only the latest message for each conversation
        if (!latestMessages.containsKey(otherUserId) ||
            message.timestamp.isAfter(latestMessages[otherUserId]!.timestamp)) {
          latestMessages[otherUserId] = message;
        }
      }

      return latestMessages.entries.map((entry) => {
        'userId': entry.key,
        'message': entry.value,
      }).toList();
    });
  }
}

