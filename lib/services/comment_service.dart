import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/comment.dart';
import '../supabase/supabase_config.dart';

class CommentService {
  final SupabaseClient _client = SupabaseConfig.client;

  Future<Comment> addComment({
    required String postId,
    required String userId,
    required String storagePath,
    required String downloadUrl,
    required int durationSeconds,
  }) async {
    final response = await _client
        .from('comments')
        .insert({
          'post_id': postId,
          'user_id': userId,
          'storage_path': storagePath,
          'download_url': downloadUrl,
          'duration_seconds': durationSeconds,
        })
        .select()
        .single();

    final rows = await _client
        .from('comments')
        .select('id')
        .eq('post_id', postId);
    await _client
        .from('recordings')
        .update({'comment_count': rows.length})
        .eq('id', postId);

    final post = await _client
        .from('recordings')
        .select('user_id')
        .eq('id', postId)
        .single();

    if (post['user_id'] != userId) {
      await _client.from('notifications').insert({
        'user_id': post['user_id'],
        'actor_id': userId,
        'type': 'comment',
        'post_id': postId,
        'read': false,
      });
    }

    return Comment.fromMap(response);
  }

  Future<List<Comment>> getComments(String postId) async {
    final response = await _client
        .from('comments')
        .select('''
          *,
          users!inner(id, "displayName", "username", "photoUrl")
        ''')
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    return response.map((d) {
      final userData = d['users'] as Map<String, dynamic>?;
      if (userData != null) {
        d['displayName'] = userData['displayName'];
        d['username'] = userData['username'];
        d['photoUrl'] = userData['photoUrl'];
      }
      return Comment.fromMap(d);
    }).toList();
  }

  Stream<List<Comment>> commentsStream(String postId) {
    return _client
        .from('comments')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .order('created_at', ascending: true)
        .map((data) => data.map((d) => Comment.fromMap(d)).toList());
  }
}
