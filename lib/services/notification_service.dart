import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification.dart';
import '../supabase/supabase_config.dart';

class NotificationService {
  final SupabaseClient _client = SupabaseConfig.client;

  Future<List<AppNotification>> getNotifications(String userId) async {
    final response = await _client
        .from('notifications')
        .select('''
          *,
          users!actor_id(id, "displayName", "username", "photoUrl")
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);

    return response.map((d) {
      final actorData = d['users'] as Map<String, dynamic>?;
      if (actorData != null) {
        d['displayName'] = actorData['displayName'];
        d['username'] = actorData['username'];
        d['photoUrl'] = actorData['photoUrl'];
      }
      return AppNotification.fromMap(d);
    }).toList();
  }

  Future<int> getUnreadCount(String userId) async {
    final response = await _client
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('read', false);

    return response.length;
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'read': true})
        .eq('id', notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'read': true})
        .eq('user_id', userId)
        .eq('read', false);
  }

  Stream<List<AppNotification>> notificationsStream(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((d) => AppNotification.fromMap(d)).toList());
  }
}
