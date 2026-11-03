class Comment {
  final String id;
  final String postId;
  final String userId;
  final String storagePath;
  final String downloadUrl;
  final int durationSeconds;
  final DateTime createdAt;
  final String? userDisplayName;
  final String? userUsername;
  final String? userPhotoUrl;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.storagePath,
    required this.downloadUrl,
    required this.durationSeconds,
    required this.createdAt,
    this.userDisplayName,
    this.userUsername,
    this.userPhotoUrl,
  });

  factory Comment.fromMap(Map<String, dynamic> data) {
    return Comment(
      id: data['id'] ?? '',
      postId: data['post_id'] ?? '',
      userId: data['user_id'] ?? '',
      storagePath: data['storage_path'] ?? '',
      downloadUrl: data['download_url'] ?? '',
      durationSeconds: data['duration_seconds'] ?? 0,
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      userDisplayName: data['displayName'],
      userUsername: data['username'],
      userPhotoUrl: data['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'post_id': postId,
      'user_id': userId,
      'storage_path': storagePath,
      'download_url': downloadUrl,
      'duration_seconds': durationSeconds,
    };
  }
}
