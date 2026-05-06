import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:get/get.dart';
import 'dart:developer';

import 'dart:io';

class ChatController extends GetxController {
  final ChatService chatService;
  final LocaleController localeController;
  final ImagePicker _imagePicker = ImagePicker();

  ChatController({required this.chatService, required this.localeController});

  final RxList<ChatModel> chats = <ChatModel>[].obs;
  final Rx<PaginationModel?> pagination = Rx<PaginationModel?>(null);

  // Chat messages
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxString currentChatId = ''.obs;

  // Message input
  final messageController = TextEditingController();
  final RxBool isSendingMessage = false.obs;
  final RxBool isSendingImage = false.obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isLoadingMessages = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadChats();
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }

  /// 📥 Chatlarni yuklash (birinchi sahifa)
  Future<void> loadChats({bool showLoading = true}) async {
    try {
      if (showLoading) {
        isLoading.value = true;
      }
      hasError.value = false;
      errorMessage.value = '';

      final language = localeController.currentLanguageName;
      log('📥 Loading chats: language=$language');

      final response = await chatService.getChatList(
        language: language,
        page: 1,
        limit: 20,
      );

      chats.value = response.chats;
      pagination.value = response.pagination;

      log('✅ Chats loaded: ${chats.length} items');
    } catch (e) {
      log('❌ Load chats error: $e');
      _addMockChats();
    } finally {
      isLoading.value = false;
    }
  }

  void _addMockChats() {
    log("📝 Mock chatlar qo'shilmoqda...");
    final now = DateTime.now();
    chats.assignAll([
      ChatModel(
        id: "mock_chat_1",
        subject: "Yula Taxi",
        type: "order",
        participants: [],
        otherUser: OtherUserModel(
          id: "mock_driver_1",
          name: "Andrey (Driver)",
          role: "driver",
          profilePhoto: null,
        ),
        lastMessage: LastMessageModel(
          id: "m1",
          message: "Men yetib keldim",
          messageType: "text",
          createdAt: now.subtract(const Duration(minutes: 5)),
        ),
        createdAt: now,
        updatedAt: now,
        orderStatus: "active",
      ),
      ChatModel(
        id: "mock_chat_2",
        subject: "Yula Taxi",
        type: "order",
        participants: [],
        otherUser: OtherUserModel(
          id: "mock_driver_2",
          name: "Jasur (Driver)",
          role: "driver",
          profilePhoto: null,
        ),
        lastMessage: LastMessageModel(
          id: "m2",
          message: "Rahmat, yaxshi yetib oling!",
          messageType: "text",
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        orderStatus: "completed",
      ),
    ]);
  }

  /// pagination
  Future<void> loadMoreChats() async {
    if (isLoadingMore.value) return;
    if (pagination.value == null) return;
    if (!pagination.value!.hasNextPage) {
      log('⚠️ No more pages to load');
      return;
    }

    try {
      isLoadingMore.value = true;

      final nextPage = pagination.value!.page + 1;
      final language = localeController.currentLanguageName;
      log('📥 Loading more chats: page=$nextPage');
      
      final response = await chatService.getChatList(
        language: language,
        page: nextPage,
        limit: 20,
      );

      chats.addAll(response.chats);
      pagination.value = response.pagination;

      log('✅ More chats loaded: +${response.chats.length} items');
    } catch (e) {
      log('❌ Load more error: $e');

      Get.snackbar(
        'Xatolik',
        'Keyingi sahifa yuklanmadi: $e',
        backgroundColor: Colors.orange,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// 🔄 Refresh (pull-to-refresh)
  Future<void> refreshChats() async {
    log('🔄 Refreshing chats');
    await loadChats(showLoading: false);
  }

  /// 🔍 Chat'ni ID bo'yicha topish
  ChatModel? getChatById(String chatId) {
    try {
      return chats.firstWhere((chat) => chat.id == chatId);
    } catch (e) {
      log('⚠️ Chat not found: $chatId');
      return null;
    }
  }

  /// 💬 Text message yuborish
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) {
      log('⚠️ Empty message');
      return;
    }

    if (currentChatId.isEmpty) {
      Get.snackbar(
        'Xatolik',
        'Chat tanlanmagan',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSendingMessage.value = true;

      log('📤 Sending message: $text');

      // Optimistic update (darhol ko'rsatish)
      final tempMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: text,
        messageType: 'text',
        isSentByUser: true,
        createdAt: DateTime.now(),
        isOptimistic: true, // Hali serverga yuborilmagan
      );

      messages.add(tempMessage);

      // Input'ni tozalash
      messageController.clear();

      // Serverga yuborish
      await chatService.sendMessage(
        chatId: currentChatId.value,
        message: text,
        messageType: 'text',
      );

      // Optimistic message'ni real message bilan almashtirish
      // (Bu yerda server response'dan real message ID olish kerak)
      final index = messages.indexOf(tempMessage);
      if (index != -1) {
        messages[index] = tempMessage.copyWith(isOptimistic: false);
      }

      log('✅ Message sent successfully');
    } catch (e) {
      log('❌ Send message error: $e');

      // Optimistic message'ni olib tashlash
      messages.removeWhere((msg) => msg.isOptimistic == true);

      Get.snackbar(
        'Xatolik',
        'Xabar yuborilmadi: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSendingMessage.value = false;
    }
  }

  /// 🖼️ Image yuborish
  Future<void> pickAndSendImage() async {
    if (currentChatId.isEmpty) {
      Get.snackbar(
        'Xatolik',
        'Chat tanlanmagan',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Image picker
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) {
        log('⚠️ No image selected');
        return;
      }

      isSendingImage.value = true;

      log('📤 Sending image: ${image.path}');

      // Optimistic update
      final tempMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: '',
        messageType: 'image',
        imageFile: File(image.path),
        isSentByUser: true,
        createdAt: DateTime.now(),
        isOptimistic: true,
      );

      messages.add(tempMessage);

      // Serverga yuborish
      final imageUrl = await chatService.sendImage(
        chatId: currentChatId.value,
        imageFile: File(image.path),
      );

      // Optimistic message'ni real message bilan almashtirish
      final index = messages.indexOf(tempMessage);
      if (index != -1) {
        messages[index] = tempMessage.copyWith(
          isOptimistic: false,
          imageUrl: imageUrl,
        );
      }

      log('✅ Image sent successfully');
    } catch (e) {
      log('❌ Send image error: $e');

      // Optimistic message'ni olib tashlash
      messages.removeWhere((msg) => msg.isOptimistic == true);

      Get.snackbar(
        'Xatolik',
        'Rasm yuborilmadi: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSendingImage.value = false;
    }
  }

  /// 📥 Chat messages'larni yuklash
  Future<void> loadMessages(String chatId) async {
    try {
      currentChatId.value = chatId;
      isLoadingMessages.value = true;
      messages.clear();

      log('📥 Loading messages for chat: $chatId');

      final loadedMessages = await chatService.getMessages(chatId);
      messages.value = loadedMessages;

      log('✅ Messages loaded: ${messages.length} items');
    } catch (e) {
      log('❌ Load messages error: $e');

      Get.snackbar(
        'Xatolik',
        'Xabarlar yuklanmadi: $e',
        backgroundColor: AppColors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingMessages.value = false;
    }
  }

  /// 📊 Statistika
  int get totalChats => pagination.value?.total ?? 0;
  int get currentPage => pagination.value?.page ?? 1;
  int get totalPages => pagination.value?.totalPages ?? 0;
  bool get hasNextPage => pagination.value?.hasNextPage ?? false;
  bool get hasPreviousPage => pagination.value?.hasPreviousPage ?? false;

  /// 🧹 Clear
  void clearChats() {
    chats.clear();
    pagination.value = null;
    hasError.value = false;
    errorMessage.value = '';
    log('🧹 Chats cleared');
  }

  void clearMessages() {
    messages.clear();
    currentChatId.value = '';
    messageController.clear();
    log('🧹 Messages cleared');
  }
}

// ═══════════════════════════════════════════════════════════
// 📦 Message Model
// ═══════════════════════════════════════════════════════════

class MessageModel {
  final String id;
  final String message;
  final String messageType;
  final File? imageFile;
  final String? imageUrl;
  final bool isSentByUser;
  final DateTime createdAt;
  final bool isOptimistic;

  MessageModel({
    required this.id,
    required this.message,
    required this.messageType,
    this.imageFile,
    this.imageUrl,
    required this.isSentByUser,
    required this.createdAt,
    this.isOptimistic = false,
  });

  MessageModel copyWith({
    String? id,
    String? message,
    String? messageType,
    File? imageFile,
    String? imageUrl,
    bool? isSentByUser,
    DateTime? createdAt,
    bool? isOptimistic,
  }) {
    return MessageModel(
      id: id ?? this.id,
      message: message ?? this.message,
      messageType: messageType ?? this.messageType,
      imageFile: imageFile ?? this.imageFile,
      imageUrl: imageUrl ?? this.imageUrl,
      isSentByUser: isSentByUser ?? this.isSentByUser,
      createdAt: createdAt ?? this.createdAt,
      isOptimistic: isOptimistic ?? this.isOptimistic,
    );
  }
}
/*
class ChatController extends GetxController {
  final ChatService chatService;
  final LocaleController localeController;

  ChatController({required this.chatService, required this.localeController});

  final RxList<ChatModel> chats = <ChatModel>[].obs;
  final Rx<PaginationModel?> pagination = Rx<PaginationModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadChats();
  }

  ///  Chatlarni yuklash (birinchi sahifa)
  Future<void> loadChats({bool showLoading = true}) async {
    try {
      if (showLoading) {
        isLoading.value = true;
      }
      hasError.value = false;
      errorMessage.value = '';

      //final language = localeController.currentLanguage;
      log('📥 Loading chats: language=$globalL10n');

      final response = await chatService.getChatList(
        language: globalL10n,
        page: 1,
        limit: 20,
      );

      chats.value = response.chats;
      pagination.value = response.pagination;

      log('✅ Chats loaded: ${chats.length} items');
    } catch (e) {
      log('❌ Load chats error: $e');
      hasError.value = true;
      errorMessage.value = e.toString();

      Get.snackbar(
        'Xatolik',
        'Chatlar yuklanmadi: $e',
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  ///  Keyingi sahifani yuklash (pagination)
  Future<void> loadMoreChats() async {
    if (isLoadingMore.value) return;
    if (pagination.value == null) return;
    if (!pagination.value!.hasNextPage) {
      log('⚠️ No more pages to load');
      return;
    }

    try {
      isLoadingMore.value = true;

      final nextPage = pagination.value!.page + 1;
      final language = localeController.currentLanguageName;
      log('📥 Loading more chats: page=$nextPage');

      final response = await chatService.getChatList(
        language: language,
        page: nextPage,
        limit: 20,
      );

      // Append new chats
      chats.addAll(response.chats);
      pagination.value = response.pagination;

      log('✅ More chats loaded: +${response.chats.length} items');
    } catch (e) {
      log('❌ Load more error: $e');

      Get.snackbar(
        'Xatolik',
        'Keyingi sahifa yuklanmadi: $e',
        backgroundColor: Colors.orange,
        colorText: AppColors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// 🔄 Refresh (pull-to-refresh)
  Future<void> refreshChats() async {
    log('🔄 Refreshing chats');
    await loadChats(showLoading: false);
  }

  /// 🔍 Chat'ni ID bo'yicha topish
  ChatModel? getChatById(String chatId) {
    try {
      return chats.firstWhere((chat) => chat.id == chatId);
    } catch (e) {
      log('⚠️ Chat not found: $chatId');
      return null;
    }
  }

  /// 📊 Statistika
  int get totalChats => pagination.value?.total ?? 0;
  int get currentPage => pagination.value?.page ?? 1;
  int get totalPages => pagination.value?.totalPages ?? 0;
  bool get hasNextPage => pagination.value?.hasNextPage ?? false;
  bool get hasPreviousPage => pagination.value?.hasPreviousPage ?? false;

  /// 🧹 Clear chats
  void clearChats() {
    chats.clear();
    pagination.value = null;
    hasError.value = false;
    errorMessage.value = '';
    log('🧹 Chats cleared');
  }
}

*/