import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yula/core/constants/colors/app_colors.dart';
import 'chat_controller.dart';

class ChatScreen extends StatelessWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatController());
    controller.setChatId(chatId);
    final textController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() => ListView.builder(
              padding: const EdgeInsets.all(16),
              reverse: true,
              itemCount: controller.messages.length,
              itemBuilder: (context, index) {
                final msg = controller.messages[controller.messages.length - 1 - index];
                return _buildMessageBubble(msg);
              },
            )),
          ),
          _buildInputArea(textController, controller),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.leftCenter,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: msg.isMe ? AppColors.green : Colors.grey[200],
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight: msg.isMe ? const Radius.circular(0) : const Radius.circular(20),
            bottomLeft: msg.isMe ? const Radius.circular(20) : const Radius.circular(0),
          ),
        ),
        child: Text(
          msg.text,
          style: TextStyle(color: msg.isMe ? Colors.white : Colors.black87),
        ),
      ),
    );
  }

  Widget _buildInputArea(TextEditingController textController, ChatController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: textController,
                decoration: InputDecoration(
                  hintText: "Xabar yozing...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              backgroundColor: AppColors.green,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: () {
                  controller.sendMessage(textController.text);
                  textController.clear();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
