import 'package:yula/core/all_file_path/all_file_path.dart';

import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _controller = Get.find<ChatController>();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// 📜 Scroll listener (pagination)
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadMoreChats();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chatlar'),
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        actions: [
          Obx(() {
            final total = _controller.totalChats;
            return Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        // Loading state
        if (_controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.green),
          );
        }

        // Error state
        if (_controller.hasError.value) {
          return _buildErrorState();
        }

        // Empty state
        if (_controller.chats.isEmpty) {
          return _buildEmptyState();
        }

        // Chat list
        return RefreshIndicator(
          onRefresh: _controller.refreshChats,
          color: AppColors.green,
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _controller.chats.length + 1, // +1 for loading indicator
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              // Loading more indicator
              if (index == _controller.chats.length) {
                return _buildLoadingMoreIndicator();
              }

              final chat = _controller.chats[index];
              return _ChatListTile(chat: chat);
            },
          ),
        );
      }),
    );
  }

  /// ❌ Error state
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          const Text(
            'Xatolik',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _controller.loadChats,
            icon: const Icon(Icons.refresh),
            label: const Text('Qayta urinish'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 📭 Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Chatlar yo\'q',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hozircha sizda chatlar mavjud emas',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  /// ⏳ Loading more indicator
  Widget _buildLoadingMoreIndicator() {
    return Obx(() {
      if (!_controller.isLoadingMore.value) {
        return const SizedBox.shrink();
      }

      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.green,
            ),
          ),
        ),
      );
    });
  }
}

class _ChatListTile extends StatelessWidget {
  final ChatModel chat;

  const _ChatListTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    final otherUser = chat.otherUser;
    final lastMessage = chat.lastMessage;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.green.withOpacity(0.1),
        backgroundImage: otherUser?.profilePhoto != null
            ? NetworkImage(otherUser!.profilePhoto!)
            : null,
        child: otherUser?.profilePhoto == null
            ? Text(
                otherUser?.name[0].toUpperCase() ?? '?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              )
            : null,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              otherUser?.name ?? 'Unknown',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Role badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _getRoleColor(otherUser?.role),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              otherUser?.role == 'driver' ? '🚗 Driver' : '👤 Passenger',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          // Last message
          if (lastMessage != null)
            Text(
              lastMessage.message,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4),
          // Time
          Text(
            timeago.format(
              lastMessage?.createdAt ?? chat.updatedAt,
              locale: 'uz',
            ),
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Order status badge
          if (chat.orderStatus != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getOrderStatusColor(chat.orderStatus),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                chat.orderStatus!,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 4),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () {
        // Navigate to chat detail
        Get.toNamed(RoutePath.chatDetail, arguments: {'chatId': chat.id});
      },
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'driver':
        return Colors.blue;
      case 'passenger':
        return AppColors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getOrderStatusColor(String? status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'active':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
