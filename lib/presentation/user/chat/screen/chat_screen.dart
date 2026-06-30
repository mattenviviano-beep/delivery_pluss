import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/not_found.dart';
import '../controller/chat_controller.dart';
import '../model/chat_model.dart';

/// شاشة الانتظار (شيمر) محسنة
class ChatShimmer extends StatelessWidget {
  const ChatShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (_, i) {
        final isMe = i.isEven;
        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isMe)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (!isMe) const SizedBox(width: 8),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.6,
                    height: 60 + (i % 3) * 20.0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(isMe ? 18 : 4),
                        topRight: Radius.circular(isMe ? 4 : 18),
                        bottomLeft: const Radius.circular(18),
                        bottomRight: const Radius.circular(18),
                      ),
                    ),
                  ),
                  if (isMe) const SizedBox(width: 8),
                  if (isMe)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// فقاعة الرسالة محسنة
class MessageBubble extends StatelessWidget {
  final ChatModel msg;
  final bool isMe;

  const MessageBubble({
    super.key,
    required this.msg,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isMe
        ? Theme.of(context).colorScheme.primary.withOpacity(0.9)
        : Colors.grey.shade200;
    final textColor = isMe ? Colors.white : Colors.grey.shade800;
    final timeColor = isMe ? Colors.white70 : Colors.grey.shade600;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, size: 18, color: Colors.grey.shade600),
              ),
            if (!isMe) const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(isMe ? 18 : 4),
                    topRight: Radius.circular(isMe ? 4 : 18),
                    bottomLeft: const Radius.circular(18),
                    bottomRight: const Radius.circular(18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.message ?? "",
                      style: TextStyle(
                        fontSize: 16,
                        color: textColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(msg.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: timeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isMe) const SizedBox(width: 8),
            if (isMe)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, size: 14, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  /// دالة جديدة لتنسيق الوقت النسبي
  String _formatTime(String? createdAt) {
    if (createdAt == null) return "";

    try {
      final dt = DateTime.parse(createdAt);
      final now = DateTime.now();
      final difference = now.difference(dt);

      if (difference.inSeconds < 5) {
        return "الآن";
      } else if (difference.inMinutes < 1) {
        return "قبل ${difference.inSeconds} ثانية";
      } else if (difference.inMinutes == 1) {
        return "قبل دقيقة";
      } else if (difference.inMinutes == 2) {
        return "قبل دقيقتين";
      } else if (difference.inMinutes < 60) {
        return "قبل ${difference.inMinutes} دقائق";
      } else if (difference.inHours == 1) {
        return "قبل ساعة";
      } else if (difference.inHours == 2) {
        return "قبل ساعتين";
      } else if (difference.inHours < 24) {
        return "قبل ${difference.inHours} ساعات";
      } else if (difference.inDays == 1) {
        return "أمس";
      } else {
        return "${dt.day}/${dt.month}/${dt.year}";
      }
    } catch (_) {
      return createdAt;
    }
  }
}

/// شريط إدخال الرسالة محسن
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => onSend(),
                        decoration: const InputDecoration(
                          enabledBorder:  InputBorder.none,
                          focusedBorder:  InputBorder.none,
                          hintText: "اكتب رسالة...",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              child: IconButton(
                onPressed: isSending ? null : onSend,
                icon: isSending
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
                    : const Icon(Icons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة المحادثة الرئيسية محسنة
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctl = Get.put(ChatController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("المحادثة"),
        centerTitle: true,
        elevation: 1,

      ),
      body: Column(
        children: [
          /// الرسائل
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.03),
                    Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  ],
                ),
              ),
              child: Obx(() {
                if (ctl.isLoading.value) return const ChatShimmer();
                if (ctl.messages.isEmpty) {
                  return const NotFound(txt: "لا توجد رسائل حتى الآن");
                }

                return ListView.builder(
                  controller: ctl.scrollCtrl,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: ctl.messages.length,
                  itemBuilder: (context, i) {
                    final msg = ctl.messages[ctl.messages.length - 1 - i];
                    final isMe = msg.senderType?.toLowerCase() == "user";
                    return MessageBubble(msg: msg, isMe: isMe);
                  },
                );
              }),
            ),
          ),

          /// شريط الإدخال
          Obx(
                () => ChatInputBar(
              controller: ctl.inputCtrl,
              isSending: ctl.isSending.value,
              onSend: ctl.sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}