import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final _fire = FirebaseFirestore.instance;

  // === 1. USER SAVE/LOAD LOGIC ===
  Future<void> saveUser(Map<String, dynamic> userData) async {
    try {
      await _fire.collection("users").doc(userData["uid"]).set(userData);
      log("User saved successfully");
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> loadUser(String uid) async {
    try {
      final res = await _fire.collection("users").doc(uid).get();
      if (res.data() != null) return res.data();
    } catch (e) {
      rethrow;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchUsers(String currentUserId) async {
    try {
      final res = await _fire
          .collection("users")
          .where("uid", isNotEqualTo: currentUserId)
          .get();
      return res.docs.map((e) => e.data()).toList();
    } catch (e) {
      rethrow;
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> fetchUserStream(
          String currentUserId) =>
      _fire
          .collection("users")
          .where("uid", isNotEqualTo: currentUserId)
          .snapshots();

  // === 2. CHAT LOGIC ===

  // Unique ID Banana
  String getChatRoomId(String user1, String user2) {
    if (user1.hashCode <= user2.hashCode) {
      return "${user1}_${user2}";
    } else {
      return "${user2}_${user1}";
    }
  }

  // Message Bhejna
  Future<void> sendMessage(
      String text, String senderId, String receiverId) async {
    try {
      String roomId = getChatRoomId(senderId, receiverId);

      await _fire
          .collection('chat_rooms')
          .doc(roomId)
          .collection('messages')
          .add({
        "text": text,
        "senderId": senderId,
        "receiverId": receiverId,
        "createdAt": FieldValue.serverTimestamp(),
        "read": false,
      });

      await _fire.collection('chat_rooms').doc(roomId).set({
        "lastMessage": text,
        "lastMessageTime": FieldValue.serverTimestamp(),
        "users": [senderId, receiverId]
      }, SetOptions(merge: true));
    } catch (e) {
      log("Error sending message: $e");
      rethrow;
    }
  }

  // Messages Lana
  Stream<QuerySnapshot> getMessages(String senderId, String receiverId) {
    String roomId = getChatRoomId(senderId, receiverId);
    return _fire
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Single Message Delete
  Future<void> deleteMessage(
      String messageId, String senderId, String receiverId) async {
    try {
      String roomId = getChatRoomId(senderId, receiverId);
      await _fire
          .collection('chat_rooms')
          .doc(roomId)
          .collection('messages')
          .doc(messageId)
          .delete();
      log("Message deleted");
    } catch (e) {
      log("Error deleting message: $e");
    }
  }

  // === 3. NEW: COMPLETE CHAT DELETE (Jo tumne manga tha) ===
  Future<void> deleteChatRoom(String chatRoomId) async {
    try {
      // Step A: Pehle Room ke saare messages dhoondo
      var snapshots = await _fire
          .collection("chatRooms") // Note: Make sure collection name same ho (chatRooms vs chat_rooms).
          // Humne upar 'chat_rooms' use kiya hai, lekin ChatService mein 'chatRooms'.
          // Safety ke liye main dono check kar leta hun, lekin tumhare ChatService ke mutabiq 'chatRooms' hona chahiye.
          // Agar tumhara purana code 'chat_rooms' use kar raha tha to wo alag folder ban gaya hoga.
          // Main yahan 'chatRooms' use kar raha hun jo naye standard ke mutabiq hai.
          .doc(chatRoomId)
          .collection("messages")
          .get();

      // Agar 'chatRooms' khali mila, to purane 'chat_rooms' ko try karte hain (Safety check)
      if (snapshots.docs.isEmpty) {
         snapshots = await _fire
          .collection("chat_rooms")
          .doc(chatRoomId)
          .collection("messages")
          .get();
      }

      // Step B: Ek ek karke saare messages delete karo
      for (var doc in snapshots.docs) {
        await doc.reference.delete();
      }

      // Step C: Aakhir mein Room khud delete karo (Dono try karenge taake kachra saaf ho)
      await _fire.collection("chatRooms").doc(chatRoomId).delete();
      await _fire.collection("chat_rooms").doc(chatRoomId).delete();
      
      log("Chat Room Deleted: $chatRoomId");
    } catch (e) {
      log("Error deleting chat room: $e");
      rethrow;
    }
  }
}