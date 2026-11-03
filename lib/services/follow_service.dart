import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/follow.dart';
import '../supabase/supabase_config.dart';

class FollowService {
  final SupabaseClient _client = SupabaseConfig.client;

  Future<void> follow(String followerId, String followingId) async {
    await _client.from('follows').insert({
      'follower_id': followerId,
      'following_id': followingId,
    });

    await _incrementCount(followerId, 'followingCount');
    await _incrementCount(followingId, 'followerCount');

    if (followerId != followingId) {
      await _client.from('notifications').insert({
        'user_id': followingId,
        'actor_id': followerId,
        'type': 'follow',
        'read': false,
      });
    }
  }

  Future<void> unfollow(String followerId, String followingId) async {
    await _client
        .from('follows')
        .delete()
        .eq('follower_id', followerId)
        .eq('following_id', followingId);

    await _decrementCount(followerId, 'followingCount');
    await _decrementCount(followingId, 'followerCount');
  }

  Future<void> _incrementCount(String userId, String column) async {
    final quoted = '"$column"';
    final result = await _client
        .from('users')
        .select(quoted)
        .eq('id', userId)
        .single();
    final current = (result[column] ?? 0) as int;
    await _client.from('users').update({column: current + 1}).eq('id', userId);
  }

  Future<void> _decrementCount(String userId, String column) async {
    final quoted = '"$column"';
    final result = await _client
        .from('users')
        .select(quoted)
        .eq('id', userId)
        .single();
    final current = (result[column] ?? 0) as int;
    await _client
        .from('users')
        .update({column: (current - 1).clamp(0, 999999)})
        .eq('id', userId);
  }

  Future<bool> isFollowing(String followerId, String followingId) async {
    final result = await _client
        .from('follows')
        .select()
        .eq('follower_id', followerId)
        .eq('following_id', followingId)
        .maybeSingle();
    return result != null;
  }

  Future<List<Follow>> getFollowers(String userId) async {
    final response = await _client
        .from('follows')
        .select()
        .eq('following_id', userId)
        .order('created_at', ascending: false);

    return response.map((d) => Follow.fromMap(d)).toList();
  }

  Future<List<Follow>> getFollowing(String userId) async {
    final response = await _client
        .from('follows')
        .select()
        .eq('follower_id', userId)
        .order('created_at', ascending: false);

    return response.map((d) => Follow.fromMap(d)).toList();
  }

  Future<List<String>> getFollowedUserIds(String userId) async {
    final follows = await _client
        .from('follows')
        .select('following_id')
        .eq('follower_id', userId);

    return follows.map<String>((f) => f['following_id'] as String).toList();
  }
}
