class AppUser {
  final String id;
  final String email;
  final String displayName;
  final String username;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final int postCount;
  final int followerCount;
  final int followingCount;
  final String? bio;
  final List<String> followers;
  final List<String> following;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.username,
    this.photoUrl,
    required this.createdAt,
    this.lastLoginAt,
    this.postCount = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.bio,
    List<String>? followers,
    List<String>? following,
  }) : followers = followers ?? [],
       following = following ?? [];

  factory AppUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      username: data['username'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      lastLoginAt: data['lastLoginAt'] != null
          ? DateTime.parse(data['lastLoginAt'])
          : null,
      postCount: data['postCount'] ?? 0,
      followerCount: data['followerCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
      bio: data['bio'],
      followers: List<String>.from(data['followers'] ?? []),
      following: List<String>.from(data['following'] ?? []),
    );
  }

  factory AppUser.fromSupabase(Map<String, dynamic> data) {
    return AppUser(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      username: data['username'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
      lastLoginAt: data['lastLoginAt'] != null
          ? DateTime.parse(data['lastLoginAt'])
          : null,
      postCount: data['postCount'] ?? 0,
      followerCount: data['followerCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
      bio: data['bio'],
      followers: List<String>.from(data['followers'] ?? []),
      following: List<String>.from(data['following'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'username': username,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'postCount': postCount,
      'followerCount': followerCount,
      'followingCount': followingCount,
      'bio': bio,
      'followers': followers,
      'following': following,
    };
  }

  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'username': username,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'postCount': postCount,
      'followerCount': followerCount,
      'followingCount': followingCount,
      'bio': bio,
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? username,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    int? postCount,
    int? followerCount,
    int? followingCount,
    String? bio,
    List<String>? followers,
    List<String>? following,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      postCount: postCount ?? this.postCount,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      bio: bio ?? this.bio,
      followers: followers ?? this.followers,
      following: following ?? this.following,
    );
  }
}
