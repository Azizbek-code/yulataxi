class ChatListResponse {
  final List<ChatModel> chats;
  final PaginationModel pagination;

  ChatListResponse({required this.chats, required this.pagination});

  factory ChatListResponse.fromJson(Map<String, dynamic> json) {
    return ChatListResponse(
      chats:
          (json['chats'] as List?)
              ?.map((e) => ChatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pagination: PaginationModel.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chats': chats.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

/// Chat modeli
class ChatModel {
  final String id;
  final String subject;
  final String type;
  final String? orderId;
  final String? orderStatus;
  final List<ParticipantModel> participants;
  final LastMessageModel? lastMessage;
  final OtherUserModel? otherUser;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatModel({
    required this.id,
    required this.subject,
    required this.type,
    this.orderId,
    this.orderStatus,
    required this.participants,
    this.lastMessage,
    this.otherUser,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      type: json['type'] as String? ?? '',
      orderId: json['order_id'] as String?,
      orderStatus: json['order_status'] as String?,
      participants:
          (json['participants'] as List?)
              ?.map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      lastMessage: json['last_message'] != null
          ? LastMessageModel.fromJson(
              json['last_message'] as Map<String, dynamic>,
            )
          : null,
      otherUser: json['other_user'] != null
          ? OtherUserModel.fromJson(json['other_user'] as Map<String, dynamic>)
          : null,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'type': type,
      'order_id': orderId,
      'order_status': orderStatus,
      'participants': participants.map((e) => e.toJson()).toList(),
      'last_message': lastMessage?.toJson(),
      'other_user': otherUser?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ParticipantModel {
  final String id;
  final String name;
  final String? profilePhoto;
  final String role;
  final DateTime joinedAt;

  ParticipantModel({
    required this.id,
    required this.name,
    this.profilePhoto,
    required this.role,
    required this.joinedAt,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      profilePhoto: json['profile_photo'] as String?,
      role: json['role'] as String? ?? '',
      joinedAt:
          DateTime.tryParse(json['joined_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'profile_photo': profilePhoto,
      'role': role,
      'joined_at': joinedAt.toIso8601String(),
    };
  }
}

class LastMessageModel {
  final String id;
  final String message;
  final String messageType;
  final DateTime createdAt;

  LastMessageModel({
    required this.id,
    required this.message,
    required this.messageType,
    required this.createdAt,
  });

  factory LastMessageModel.fromJson(Map<String, dynamic> json) {
    return LastMessageModel(
      id: json['id'] as String? ?? '',
      message: json['message'] as String? ?? '',
      messageType: json['message_type'] as String? ?? 'text',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'message_type': messageType,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class OtherUserModel {
  final String id;
  final String name;
  final String? profilePhoto;
  final String role;

  OtherUserModel({
    required this.id,
    required this.name,
    this.profilePhoto,
    required this.role,
  });

  factory OtherUserModel.fromJson(Map<String, dynamic> json) {
    return OtherUserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      profilePhoto: json['profile_photo'] as String?,
      role: json['role'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'profile_photo': profilePhoto,
      'role': role,
    };
  }
}

/// Pagination
class PaginationModel {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      total: json['total'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
}
