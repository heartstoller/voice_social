class AppNotification {
  final String id;
  final String userId;
  final String actorId;
  final String type;
  final String? postId;
  final bool read;
  final DateTime createdAt;
  final String? actorDisplayName;
  final String? actorUsername;
  final String? actorPhotoUrl;

  AppNotification({
    required this.id,
    required this.userId,
    required this.actorId,
    required this.type,
    this.postId,
    this.read = false,
    required this.createdAt,
    this.actorDisplayName,
    this.actorUsername,
    this.actorPhotoUrl,
  });

  factory AppNotification.fromMap(Map<String, dynamic> data) {
    return AppNotification(
      id: data['id'] ?? '',
      userId: data['user_id'] ?? '',
      actorId: data['actor_id'] ?? '',
      type: data['type'] ?? '',
      postId: data['post_id'],
      read: data['read'] ?? false,
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      actorDisplayName: data['displayName'],
      actorUsername: data['username'],
      actorPhotoUrl: data['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'actor_id': actorId,
      'type': type,
      'post_id': postId,
      'read': read,
    };
  }
}
