class Post {
  final String id;
  final String userId;
  final String storagePath;
  final String downloadUrl;
  final int durationSeconds;
  final String? caption;
  final String? fileName;
  final int likeCount;
  final int commentCount;
  final int repostCount;
  final DateTime createdAt;
  final String? userDisplayName;
  final String? userUsername;
  final String? userPhotoUrl;

  Post({
    required this.id,
    required this.userId,
    required this.storagePath,
    required this.downloadUrl,
    required this.durationSeconds,
    this.caption,
    this.fileName,
    this.likeCount = 0,
    this.commentCount = 0,
    this.repostCount = 0,
    required this.createdAt,
    this.userDisplayName,
    this.userUsername,
    this.userPhotoUrl,
  });

  factory Post.fromMap(Map<String, dynamic> data) {
    return Post(
      id: data['id'] ?? '',
      userId: data['user_id'] ?? '',
      storagePath: data['storage_path'] ?? '',
      downloadUrl: data['download_url'] ?? '',
      durationSeconds: data['duration_seconds'] ?? 0,
      caption: data['caption'],
      fileName: data['file_name'],
      likeCount: data['like_count'] ?? 0,
      commentCount: data['comment_count'] ?? 0,
      repostCount: data['retape_count'] ?? 0,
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
      'user_id': userId,
      'storage_path': storagePath,
      'download_url': downloadUrl,
      'duration_seconds': durationSeconds,
      'caption': caption,
      'file_name': fileName,
      'like_count': likeCount,
      'comment_count': commentCount,
      'retape_count': repostCount,
    };
  }
}
