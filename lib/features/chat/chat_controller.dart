import 'package:get/get.dart';
import '../orders/order_socket_service.dart';

class ChatMessage {
  final String senderId;
  final String text;
  final DateTime time;
  final bool isMe;

  ChatMessage({required this.senderId, required this.text, required this.time, required this.isMe});
}

class ChatController extends GetxController {
  final OrderSocketService _socketService = Get.find<OrderSocketService>();
  
  var messages = <ChatMessage>[].obs;
  var currentChatId = RxnString();

  @override
  void onInit() {
    super.onInit();
    _socketService.onChatMessage = (data) {
      // data: { chatId, message, senderId }
      if (data['chatId'] == currentChatId.value) {
        messages.add(ChatMessage(
          senderId: data['senderId'],
          text: data['message'],
          time: DateTime.now(),
          isMe: false,
        ));
      }
    };
  }

  void setChatId(String id) {
    if (currentChatId.value == id) return;
    currentChatId.value = id;
    messages.clear();
    // Fetch chat history from API if needed
  }

  void sendMessage(String text) {
    if (currentChatId.value == null || text.trim().isEmpty) return;
    
    _socketService.sendMessage(currentChatId.value!, text);
    
    messages.add(ChatMessage(
      senderId: 'me',
      text: text,
      time: DateTime.now(),
      isMe: true,
    ));
  }
}
