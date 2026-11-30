import 'package:chat_app/features/chat/models/message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


Widget buildMessagesStatusIcon(MessageModel message, String uid) {
  final currentUserId = FirebaseAuth.instance.currentUser?.uid;

  if (message.senderId != currentUserId) {
    return const SizedBox();
  }

  return StreamBuilder<DocumentSnapshot>(
    stream: FirebaseFirestore.instance.collection("users").doc(uid).snapshots(),
    builder: (context, userSnapshot) {
      bool isReceiverOnline = false;

      if (userSnapshot.hasData && userSnapshot.data!.exists) {
        final userData = userSnapshot.data!.data() as Map<String, dynamic>;
        isReceiverOnline = userData['isOnline'] ?? false;
      }

      final isMessageRead = message.readBy?.containsKey(uid) ?? false;

      if (isMessageRead) {
        return const Icon(Icons.done_all, size: 16, color: Colors.white);
      } else if (isReceiverOnline) {
        return const Icon(Icons.done_all, size: 16, color: Colors.black54);
      } else {
        return const Icon(Icons.check, size: 16, color: Colors.black54);
      }
    },
  );
}
