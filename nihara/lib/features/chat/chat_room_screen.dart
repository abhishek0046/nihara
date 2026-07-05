import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/chat_service.dart';

/// The active chat room screen for real-time WebSocket messaging.
class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
  });

  final String otherUserId;
  final String otherUserName;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final String? _myId = supabase.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    ChatService.activeChatRoomId = widget.otherUserId;
    ChatService.markMessagesAsRead(widget.otherUserId);
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    if (ChatService.activeChatRoomId == widget.otherUserId) {
      ChatService.activeChatRoomId = null;
    }
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _handleSend() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    _msgController.clear();
    try {
      await ChatService.sendMessage(widget.otherUserId, text);
      // Let stream trigger automatic scroll
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to send: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF9E8BDE); // Indigo theme color

    return Scaffold(
      backgroundColor: const Color(0xFF0F0B0C), // Matching portal dark background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 18),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/chat');
            }
          },
        ),
        title: Column(
          children: [
            Text(
              widget.otherUserName,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            const Text(
              '🔒 End-to-End WebSocket Secure',
              style: TextStyle(color: Colors.green, fontSize: 9, letterSpacing: 0.5),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam_outlined, color: Colors.white54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white54),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          const Divider(color: Colors.white10, height: 1),
          
          // ── 1. Realtime Message Thread ──────────────────────────────
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: ChatService.streamMessages(widget.otherUserId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF9E8BDE)));
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)),
                  );
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 40, color: Colors.white.withValues(alpha: 0.15)),
                        const SizedBox(height: 12),
                        const Text(
                          'No messages yet. Say hello over the secure WebSocket!',
                          style: TextStyle(color: Colors.white30, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                // Scroll to bottom and mark incoming messages as read on new stream arrivals
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                  ChatService.markMessagesAsRead(widget.otherUserId);
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
                  itemCount: messages.length,
                  itemBuilder: (_, index) {
                    final msg = messages[index];
                    final isMe = msg['sender_id'] == _myId;
                    
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMe
                              ? themeColor.withValues(alpha: 0.8) // Indigo for Me
                              : Colors.white.withValues(alpha: 0.05), // Dark grey for Them
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 16),
                          ),
                          border: Border.all(
                            color: isMe
                                ? Colors.transparent
                                : Colors.white.withValues(alpha: 0.08),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          msg['content'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ── 2. Message Input Bar ────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0F0B0C),
              border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
            ),
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              bottom: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5), // Solid light-grey pill box for absolute legibility
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextField(
                                controller: _msgController,
                                style: const TextStyle(color: Colors.black87, fontSize: 13), // Dark text for 100% legibility
                                cursorColor: Colors.black87,
                                decoration: const InputDecoration(
                                  hintText: 'Type a secure message...',
                                  hintStyle: TextStyle(color: Colors.black38, fontSize: 13), // Dark-grey hint text
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _handleSend(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: themeColor,
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        onPressed: _handleSend,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
