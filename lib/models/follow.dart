class Follow {
  final String id;
  final String followerId;
  final String followingId;
  final DateTime createdAt;

  Follow({
    required this.id,
    required this.followerId,
    required this.followingId,
    required this.createdAt,
  });

  factory Follow.fromMap(Map<String, dynamic> data) {
    return Follow(
      id: data['id'] ?? '',
      followerId: data['follower_id'] ?? '',
      followingId: data['following_id'] ?? '',
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
    );
  }
}
