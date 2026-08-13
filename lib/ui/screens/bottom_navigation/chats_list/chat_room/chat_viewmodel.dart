import 'dart:async';
import 'dart:developer';

import 'package:chat_app/core/models/message_model.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/other/base_viewmodel.dart';
import 'package:chat_app/core/services/chat_service.dart';
import 'package:flutter/material.dart';

class ChatViewmodel extends BaseViewmodel {
  final ChatService _chatService;
  final UserModel _currentUser;
  final UserModel _receiver;

  StreamSubscription? _subscription;

  ChatViewmodel(this._chatService, this._currentUser, this._receiver) {
    getChatRoom();

    _subscription = _chatService.getMessages(chatRoomId).listen((messages) {
      _messages = messages.docs.map((e) => Message.fromMap(e.data())).toList();
      notifyListeners();
    });
  }

  String chatRoomId = "";

  final _messageController = TextEditingController();

  TextEditingController get controller => _messageController;

  List<Message> _messages = [];

  List<Message> get messages => _messages;

  // Chat Room ID Generation
  getChatRoom() {
    if (_currentUser.uid.hashCode > _receiver.uid.hashCode) {
      chatRoomId = "${_currentUser.uid}_${_receiver.uid}";
    } else {
      chatRoomId = "${_receiver.uid}_${_currentUser.uid}";
    }
  }

  // === MESSAGE SEND ===
  saveMessage() async {
    log("Send Message");
    try {
      if (_messageController.text.isEmpty) {
        throw Exception("Please enter some text");
      }
      final now = DateTime.now();

      final message = Message(
          id: now.millisecondsSinceEpoch.toString(),
          content: _messageController.text,
          senderId: _currentUser.uid,
          receiverId: _receiver.uid,
          timestamp: now);

      await _chatService.saveMessage(message.toMap(), chatRoomId);

      _chatService.updateLastMessage(_currentUser.uid!, _receiver.uid!,
          message.content!, now.millisecondsSinceEpoch);

      _messageController.clear();
    } catch (e) {
      rethrow;
    }
  }

  // === SINGLE MESSAGE DELETE ===
  deleteMessage(String messageId) async {
    try {
      await _chatService.deleteMessage(chatRoomId, messageId);
      log("Message Deleted: $messageId");
    } catch (e) {
      log("Error deleting message: $e");
    }
  }

  // === NEW: COMPLETE CHAT DELETE ===
  deleteCompleteChat() async {
    try {
      // 1. Service ko bolo poora room uda de
      await _chatService.deleteChatRoom(chatRoomId);
      log("Complete Chat Deleted");
      // 2. Chat delete hone ke baad user ko wapis bhej dena chahiye (UI mein)
    } catch (e) {
      log("Error deleting chat: $e");
      rethrow;
    }
  }

  @override
  void dispose() {
    super.dispose();
    _subscription?.cancel();
  }
}