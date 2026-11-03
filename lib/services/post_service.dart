import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post.dart';
import '../supabase/supabase_config.dart';

class PostService {
  final SupabaseClient _client = SupabaseConfig.client;

  Future<Post> createPost({
    required String userId,
    required String storagePath,
    required String downloadUrl,
    required int durationSeconds,
    String? caption,
  }) async {
    final response = await _client
        .from('recordings')
        .insert({
          'user_id': userId,
          'storage_path': storagePath,
          'download_url': downloadUrl,
          'duration_seconds': durationSeconds,
          'caption': caption,
          'file_name': storagePath.split('/').last,
        })
        .select()
        .single();

    final currentUser = await _client
        .from('users')
        .select('"postCount"')
        .eq('id', userId)
        .single();
    final currentCount = (currentUser['postCount'] ?? 0) as int;
    await _client
        .from('users')
        .update({'postCount': currentCount + 1})
        .eq('id', userId);

    return Post.fromMap(response);
  }

  Future<List<Post>> getFeed(String userId) async {
    final followedIds = await _getFollowedUserIds(userId);

    List<dynamic> response;
    if (followedIds.isEmpty) {
      response = await _client
          .from('recordings')
          .select('*, users!inner(id, "displayName", "username", "photoUrl")')
          .order('created_at', ascending: false)
          .limit(20);
    } else {
      final queries = followedIds.map((id) => 'user_id.eq.$id').join(',');
      response = await _client
          .from('recordings')
          .select('*, users!inner(id, "displayName", "username", "photoUrl")')
          .or(queries)
          .order('created_at', ascending: false)
          .limit(20);
    }

    return _parsePosts(response);
  }

  Future<List<Post>> getTrendingPosts({int limit = 20}) async {
    final response = await _client
        .from('recordings')
        .select('*, users!inner(id, "displayName", "username", "photoUrl")')
        .order('like_count', ascending: false)
        .order('comment_count', ascending: false)
        .limit(limit);

    return _parsePosts(response);
  }

  Future<List<Post>> getRecentPosts({int limit = 20}) async {
    final response = await _client
        .from('recordings')
        .select('*, users!inner(id, "displayName", "username", "photoUrl")')
        .order('created_at', ascending: false)
        .limit(limit);

    return _parsePosts(response);
  }

  Future<List<Post>> getUserPosts(String userId) async {
    final response = await _client
        .from('recordings')
        .select('*, users!inner(id, "displayName", "username", "photoUrl")')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return _parsePosts(response);
  }

  Future<Post?> getPost(String postId) async {
    final response = await _client
        .from('recordings')
        .select('*, users!inner(id, "displayName", "username", "photoUrl")')
        .eq('id', postId)
        .maybeSingle();

    if (response == null) return null;
    final row = Map<String, dynamic>.from(response);
    final userData = row['users'] as Map<String, dynamic>?;
    if (userData != null) {
      row['displayName'] = userData['displayName'];
      row['username'] = userData['username'];
      row['photoUrl'] = userData['photoUrl'];
    }
    return Post.fromMap(row);
  }

  Stream<List<Post>> feedStream(String userId) {
    return _client
        .from('recordings')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(50)
        .map((data) => data.map((d) => Post.fromMap(d)).toList());
  }

  Future<void> toggleLike(String postId, String userId) async {
    final existing = await _client
        .from('likes')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from('likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId);
    } else {
      await _client.from('likes').insert({
        'post_id': postId,
        'user_id': userId,
      });

      final post = await _client
          .from('recordings')
          .select('user_id')
          .eq('id', postId)
          .single();
      if (post['user_id'] != userId) {
        await _client.from('notifications').insert({
          'user_id': post['user_id'],
          'actor_id': userId,
          'type': 'like',
          'post_id': postId,
          'read': false,
        });
      }
    }
    await _syncLikeCount(postId);
  }

  Future<bool> isLiked(String postId, String userId) async {
    final result = await _client
        .from('likes')
        .select('id')
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();
    return result != null;
  }

  Future<void> toggleRepost(String postId, String userId) async {
    final existing = await _client
        .from('retapes')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from('retapes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId);
    } else {
      await _client.from('retapes').insert({
        'post_id': postId,
        'user_id': userId,
      });

      final post = await _client
          .from('recordings')
          .select('user_id')
          .eq('id', postId)
          .single();
      if (post['user_id'] != userId) {
        await _client.from('notifications').insert({
          'user_id': post['user_id'],
          'actor_id': userId,
          'type': 'retape',
          'post_id': postId,
          'read': false,
        });
      }
    }
    await _syncRepostCount(postId);
  }

  Future<bool> isReposted(String postId, String userId) async {
    final result = await _client
        .from('retapes')
        .select('id')
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();
    return result != null;
  }

  Future<void> _syncLikeCount(String postId) async {
    final rows = await _client.from('likes').select('id').eq('post_id', postId);
    await _client
        .from('recordings')
        .update({'like_count': rows.length})
        .eq('id', postId);
  }

  Future<void> _syncRepostCount(String postId) async {
    final rows = await _client
        .from('retapes')
        .select('id')
        .eq('post_id', postId);
    await _client
        .from('recordings')
        .update({'retape_count': rows.length})
        .eq('id', postId);
  }

  Future<List<String>> _getFollowedUserIds(String userId) async {
    final follows = await _client
        .from('follows')
        .select('following_id')
        .eq('follower_id', userId);

    return follows.map<String>((f) => f['following_id'] as String).toList();
  }

  List<Post> _parsePosts(List<dynamic> data) {
    return data.map((d) {
      final row = Map<String, dynamic>.from(d as Map);
      final userData = row['users'] as Map<String, dynamic>?;
      if (userData != null) {
        row['displayName'] = userData['displayName'];
        row['username'] = userData['username'];
        row['photoUrl'] = userData['photoUrl'];
      }
      return Post.fromMap(row);
    }).toList();
  }
}
