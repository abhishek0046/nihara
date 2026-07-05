import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

/// Production-grade Service layer mapping Dart calls to Supabase Realtime (WebSockets)
class ChatService {
  ChatService._();

  /// 🔎 Search for users by their unique username handle or full name
  static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final sanitizedQuery = query.startsWith('@') ? query.substring(1) : query;
    try {
      final response = await supabase
          .from('profiles')
          .select('id, full_name, username')
          .or('username.ilike.%$sanitizedQuery%,full_name.ilike.%$sanitizedQuery%')
          .limit(10);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  /// ✉️ Send a new connection invitation (friend request)
  static Future<void> sendConnectionRequest(String receiverId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) throw Exception('Authentication Required');
    
    await supabase.from('connections').insert({
      'sender_id': myId,
      'receiver_id': receiverId,
      'status': 'pending',
    });
  }

  /// ✅ Accept a pending connection invitation
  static Future<void> acceptConnectionRequest(String senderId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) throw Exception('Authentication Required');
    
    await supabase
        .from('connections')
        .update({'status': 'accepted'})
        .eq('sender_id', senderId)
        .eq('receiver_id', myId);
  }

  /// 📯 Realtime WebSocket Stream of pending connection invitations
  static Stream<List<Map<String, dynamic>>> streamPendingRequests() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return Stream.value([]);
    
    return supabase
        .from('connections')
        .stream(primaryKey: ['id'])
        .eq('receiver_id', myId)
        .asyncMap((list) async {
          final enriched = <Map<String, dynamic>>[];
          // Filter locally in Dart to bypass Supabase's single-eq WebSocket filter limit
          final pendingRows = list.where((row) => row['status'] == 'pending');
          
          for (final row in pendingRows) {
            try {
              final senderProfile = await supabase
                  .from('profiles')
                  .select('full_name, username')
                  .eq('id', row['sender_id'])
                  .single();
              
              enriched.add({
                'id': row['id'],
                'sender_id': row['sender_id'],
                'name': senderProfile['full_name'] ?? 'Unknown',
                'username': '@${senderProfile['username'] ?? 'unknown'}',
              });
            } catch (_) {}
          }
          return enriched;
        });
  }

  /// Global state to track which chat room is currently open, to avoid duplicate notifications
  static String? activeChatRoomId;

  /// 👥 Realtime WebSocket Stream of accepted active chat connections
  /// Streams from 'messages' table so any new messages immediately rebuild lists with unread badge states.
  static Stream<List<Map<String, dynamic>>> streamActiveChats() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return Stream.value([]);

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .asyncMap((_) async {
          // Fetch the core friendship connections
          final connList = await supabase
              .from('connections')
              .select('sender_id, receiver_id, status')
              .or('sender_id.eq.$myId,receiver_id.eq.$myId');

          final enriched = <Map<String, dynamic>>[];
          for (final row in connList) {
            if (row['status'] != 'accepted') continue;
            final isSender = row['sender_id'] == myId;
            final otherId = isSender ? row['receiver_id'] : row['sender_id'];

            try {
              final otherProfile = await supabase
                  .from('profiles')
                  .select('full_name, username')
                  .eq('id', otherId)
                  .single();
                  
              // Query last message dynamically
              final lastMsgResponse = await supabase
                  .from('messages')
                  .select('content')
                  .or('and(sender_id.eq.$myId,receiver_id.eq.$otherId),and(sender_id.eq.$otherId,receiver_id.eq.$myId)')
                  .order('created_at', ascending: false)
                  .limit(1)
                  .maybeSingle();

              // Query count of unread incoming messages from this user to me
              final unreadResponse = await supabase
                  .from('messages')
                  .select('id')
                  .eq('sender_id', otherId)
                  .eq('receiver_id', myId)
                  .eq('is_read', false)
                  .limit(1);

              enriched.add({
                'id': otherId,
                'name': otherProfile['full_name'] ?? 'Unknown User',
                'username': '@${otherProfile['username'] ?? 'unknown'}',
                'lastMsg': lastMsgResponse != null ? lastMsgResponse['content'] : 'No messages yet. Say hello!',
                'hasUnread': unreadResponse.isNotEmpty,
              });
            } catch (_) {}
          }
          return enriched;
        });
  }

  /// 💬 Realtime WebSocket Stream of secure messages in a chat room
  static Stream<List<Map<String, dynamic>>> streamMessages(String otherUserId) {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return Stream.value([]);

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((list) {
          // Perform local matching for private chat parameters
          return list.where((row) {
            final sender = row['sender_id'];
            final receiver = row['receiver_id'];
            return (sender == myId && receiver == otherUserId) ||
                   (sender == otherUserId && receiver == myId);
          }).map((row) => {
            'sender_id': row['sender_id'],
            'receiver_id': row['receiver_id'],
            'content': row['content'],
            'created_at': row['created_at'],
          }).toList();
        });
  }

  /// ✉️ Dispatch a new message onto the live WebSocket stream
  static Future<void> sendMessage(String receiverId, String content) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) throw Exception('Authentication Required');
    
    await supabase.from('messages').insert({
      'sender_id': myId,
      'receiver_id': receiverId,
      'content': content,
    });
  }

  /// 📖 Mark incoming messages from a specific user as read
  static Future<void> markMessagesAsRead(String otherUserId) async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;
    
    try {
      await supabase
          .from('messages')
          .update({'is_read': true})
          .eq('sender_id', otherUserId)
          .eq('receiver_id', myId)
          .eq('is_read', false);
    } catch (_) {}
  }

  /// 📯 Realtime WebSocket Stream of total unread messages count for the logged-in user
  static Stream<int> streamTotalUnreadCount() {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return Stream.value(0);

    return supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .map((list) {
          // Count incoming messages that are unread
          return list.where((row) => 
            row['receiver_id'] == myId && 
            row['is_read'] == false
          ).length;
        });
  }
}
