import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:laravel_echo/laravel_echo.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../../../../core/api_connect.dart';
import '../../../../main.dart';
import '../model/chat_model.dart';
import 'chat_class.dart';

class ChatController extends GetxController {
  final RxList<ChatModel> messages = <ChatModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final inputCtrl = TextEditingController();
  final scrollCtrl = ScrollController();

  static const String pusherKey = "e8e703868ff383f1cfeb";
  static const String pusherCluster = "us2";

  // late Echo echo;
  late PusherConfig pusherConfig;

  @override
  void onInit() {
    super.onInit();
    fetchChat();
    pusherConfig = PusherConfig();

    pusherConfig.initPusher(onEvent, roomId: id);
  }

  void onEvent(PusherEvent event) {
 // هيكون String JSON

    try {
      final decoded = jsonDecode(event.data);

      // ناخذ الرسالة من داخل الـ JSON
      if (decoded is Map && decoded.containsKey("message")) {
        final msgJson = decoded["message"];

        final msg = ChatModel.fromJson(msgJson);
        messages.add(msg);
        _scrollToBottom();

      } else {
      }
    } catch (e) {
    }
  }

  @override
  void onClose() {
    inputCtrl.dispose();
    scrollCtrl.dispose();
    // echo.disconnect();
    super.onClose();
  }

  Future<void> fetchChat() async {
    try {
      isLoading.value = true;
      final resp = await ApiConnect().getData('messages');
      if (resp != null) {
        final body = jsonDecode(resp.body);
        final list = (body['messages'] as List?) ?? [];
        messages.value = list.map((e) => ChatModel.fromJson(e)).toList();
        _scrollToBottom();
      }
    } catch (e) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendMessage() async {
    final text = inputCtrl.text.trim();
    if (text.isEmpty || isSending.value) return;

    try {
      isSending.value = true;
      final resp = await ApiConnect().postData('messages', {'message': text});
      if (resp != null) {
        // final parsed = jsonDecode(resp.body);
        // final obj = parsed['message_data'];
        // final msg = ChatModel.fromJson(obj);
        // messages.add(msg);
        inputCtrl.clear();
        _scrollToBottom();
      }
    } catch (e) {
    } finally {
      isSending.value = false;
    }
  }




  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollCtrl.hasClients) {
        scrollCtrl.animateTo(
          scrollCtrl.position.minScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
