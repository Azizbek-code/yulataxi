import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/infrastructure/models/notification/notification_model.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final ApiClient _apiClient = Get.find<ApiClient>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();
  
  List<NotificationModel> _list = [];
  int _unreadCount = 0;
  bool _loading = true;
  int _page = 1;
  bool _hasMore = true;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 100) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _page = 1; });
    try {
      final res = await _apiClient.get(
        Endpoints.myNotifications,
        queryParameters: {'page': 1, 'limit': 20},
      );
      
      if (res.statusCode == 200) {
        final data = res.data;
        setState(() {
          _list = (data['data'] as List)
              .map((e) => NotificationModel.fromJson(e))
              .toList();
          _unreadCount = data['unread_count'] ?? 0;
          _hasMore = (data['pagination']['total_pages'] ?? 1) > 1;
        });
      }
    } catch (e) {
      debugPrint("Load notifications error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore) return;
    _page++;
    try {
      final res = await _apiClient.get(
        Endpoints.myNotifications,
        queryParameters: {'page': _page, 'limit': 20},
      );
      
      if (res.statusCode == 200) {
        final data = res.data;
        final more = (data['data'] as List)
            .map((e) => NotificationModel.fromJson(e))
            .toList();
        setState(() {
          _list.addAll(more);
          _hasMore = _page < (data['pagination']['total_pages'] ?? 1);
        });
      }
    } catch (e) {
      debugPrint("Load more notifications error: $e");
    }
  }

  Future<void> _markRead(int index) async {
    final notif = _list[index];
    if (notif.isRead) return;
    
    try {
      await _apiClient.put(Endpoints.markAsRead(notif.id));
      setState(() {
        _list[index] = notif.copyWith(isRead: true);
        _unreadCount = (_unreadCount - 1).clamp(0, 999);
      });
    } catch (e) {
      debugPrint("Mark read error: $e");
    }
  }

  Future<void> _markAllRead() async {
    try {
      await _apiClient.put(Endpoints.markAllAsRead);
      setState(() {
        _list = _list.map((n) => n.copyWith(isRead: true)).toList();
        _unreadCount = 0;
      });
    } catch (e) {
      debugPrint("Mark all read error: $e");
    }
  }

  Future<void> _delete(int index) async {
    try {
      await _apiClient.delete(Endpoints.deleteNotification(_list[index].id));
      setState(() => _list.removeAt(index));
    } catch (e) {
      debugPrint("Delete notification error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text('Bildirishnomalar', style: TextStyle(color: Colors.black)),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 10,
                backgroundColor: Colors.red,
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text("Barchasini o'qi", style: TextStyle(color: AppColors.green)),
            ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.green,
              child: _list.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Bildirishnomalar yo\'q',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      controller: _scroll,
                      itemCount: _list.length + (_hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        if (index == _list.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(color: AppColors.green),
                            ),
                          );
                        }
                        final notif = _list[index];
                        return Dismissible(
                          key: Key(notif.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) => _delete(index),
                          child: _NotificationTile(
                            notif: notif,
                            onTap: () => _markRead(index),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notif;
  final VoidCallback onTap;

  const _NotificationTile({required this.notif, required this.onTap});

  IconData get _icon {
    switch (notif.type) {
      case 'order_accepted':   return Icons.check_circle_outline;
      case 'order_on_the_way': return Icons.directions_car;
      case 'order_completed':  return Icons.done_all;
      case 'order_cancelled':  return Icons.cancel_outlined;
      case 'order_assigned':   return Icons.assignment_ind_outlined;
      case 'promo':            return Icons.local_offer_outlined;
      default:                 return Icons.notifications_outlined;
    }
  }

  Color get _color {
    switch (notif.type) {
      case 'order_accepted':
      case 'order_completed':  return Colors.green;
      case 'order_on_the_way': return Colors.blue;
      case 'order_cancelled':  return Colors.red;
      case 'promo':            return Colors.orange;
      default:                 return Colors.grey;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60)  return 'Hozirgina';
    if (diff.inMinutes < 60)  return '${diff.inMinutes} daqiqa oldin';
    if (diff.inHours < 24)    return '${diff.inHours} soat oldin';
    if (diff.inDays < 7)      return '${diff.inDays} kun oldin';
    return '${dt.day}.${dt.month}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: notif.isRead ? null : Colors.blue.withOpacity(0.03),
      leading: CircleAvatar(
        backgroundColor: _color.withOpacity(0.1),
        child: Icon(_icon, color: _color, size: 20),
      ),
      title: Text(
        notif.title,
        style: TextStyle(
          fontWeight: notif.isRead ? FontWeight.normal : FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notif.message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            _timeAgo(notif.createdAt),
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
      isThreeLine: true,
      trailing: notif.isRead
          ? null
          : Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
      onTap: onTap,
    );
  }
}
