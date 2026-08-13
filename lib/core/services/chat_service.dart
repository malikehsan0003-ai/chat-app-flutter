import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final _fire = FirebaseFirestore.instance;

  // === 1. MESSAGE SAVE KARNA (FIXED ID KE SAATH) ===
  saveMessage(Map<String, dynamic> message, String chatRoomId) async {
    try {
      await _fire
          .collection("chatRooms")
          .doc(chatRoomId)
          .collection("messages")
          .doc(message['id'])
          .set(message);
    } catch (e) {
      rethrow;
    }
  }

  // === 2. SINGLE MESSAGE DELETE KARNA ===
  deleteMessage(String chatRoomId, String messageId) async {
    try {
      await _fire
          .collection("chatRooms")
          .doc(chatRoomId)
          .collection("messages")
          .doc(messageId)
          .delete();
    } catch (e) {
      rethrow;
    }
  }

  // === 3. UPDATE LAST MESSAGE ===
  updateLastMessage(String currentUid, String receiverUid, String message,
      int timestamp) async {
    try {
      // Future mein hum yahan Chat List update karenge
    } catch (e) {
      rethrow;
    }
  }

  // === 4. GET MESSAGES ===
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatRoomId) {
    return _fire
        .collection("chatRooms")
        .doc(chatRoomId)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }

  // === 5. NEW: COMPLETE CHAT DELETE KARNA (Poora Room) ===
  Future<void> deleteChatRoom(String chatRoomId) async {
    try {
      // Step A: Pehle Room ke saare messages dhoondo
      var snapshots = await _fire
          .collection("chatRooms")
          .doc(chatRoomId)
          .collection("messages")
          .get();

      // Step B: Ek ek karke saare messages delete karo
      for (var doc in snapshots.docs) {
        await doc.reference.delete();
      }

      // Step C: Aakhir mein Room khud delete karo
      await _fire.collection("chatRooms").doc(chatRoomId).delete();
    } catch (e) {
      rethrow;
    }
  }
}