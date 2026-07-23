import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/firestore_fields.dart';
import '../../../providers/providers.dart';
import '../../../providers/user_provider.dart';

/// Tab Chat — Realtime Chat untuk Touring
///
/// Support:
/// - Text
/// - Foto (future)
/// - Share Lokasi
/// - Voice Note (future)
class TabChatWidget extends ConsumerStatefulWidget {
  final String touringId;

  const TabChatWidget({super.key, required this.touringId});

  @override
  ConsumerState<TabChatWidget> createState() => _TabChatWidgetState();
}

class _TabChatWidgetState extends ConsumerState<TabChatWidget> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    try {
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.sendMessage(
        touringId: widget.touringId,
        messageData: {
          FirestoreFields.senderUid: uid,
          FirestoreFields.message: text,
          FirestoreFields.createdAt: firestore.serverTimestamp,
          FirestoreFields.isRead: false,
          FirestoreFields.readBy: [],
        },
      );
      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengirim: $e')));
      }
    }
  }

  void _shareLocation() {
    // Placeholder untuk share lokasi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Fitur share lokasi akan segera hadir'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestore = ref.read(firestoreServiceProvider);
    final messagesStream = firestore.messagesStream(widget.touringId);

    return Column(
      children: [
        Expanded(
          child: StreamBuilder(
            stream: messagesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final messages = snapshot.data?.docs ?? [];

              if (messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 48,
                        color: _textLight.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada pesan',
                        style: TextStyle(color: _textLight, fontSize: 14),
                      ),
                      const Text(
                        'Kirim pesan pertama!',
                        style: TextStyle(color: _textLight, fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index].data();
                  final isOwn =
                      msg[FirestoreFields.senderUid] ==
                      ref.read(currentUidProvider);

                  return _buildMessageBubble(msg, isOwn);
                },
              );
            },
          ),
        ),
        // Input
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _cardBg,
            border: Border(
              top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                // Share location
                IconButton(
                  icon: const Icon(
                    Icons.location_on_rounded,
                    color: Colors.blue,
                    size: 22,
                  ),
                  onPressed: _shareLocation,
                ),
                const SizedBox(width: 4),
                // Text field
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Ketik pesan...',
                      filled: true,
                      fillColor: _white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 4),
                // Send button
                Material(
                  color: _primaryRed,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: _sendMessage,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 44,
                      height: 44,
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isOwn) {
    final text = (msg[FirestoreFields.message] ?? '').toString();
    final time = (msg[FirestoreFields.createdAt] as dynamic)?.toDate();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: isOwn
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isOwn) const SizedBox(width: 40),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isOwn ? _primaryRed : _cardBg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(isOwn ? 14 : 4),
                  bottomRight: Radius.circular(isOwn ? 4 : 14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: isOwn ? Colors.white : _textDark,
                      fontSize: 13,
                    ),
                  ),
                  if (time != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 10,
                          color: isOwn ? Colors.white70 : _textLight,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isOwn) const SizedBox(width: 40),
        ],
      ),
    );
  }
}
