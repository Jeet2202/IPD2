// File:
// lib/customer/chat/chat_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {
      'isMe': false,
      'text': 'Hello! I have accepted your booking for Switchboard Repair.',
      'time': '10:18 AM',
      'type': 'text',
    },
    {
      'isMe': true,
      'text': 'Hi Ramesh! Please bring extra 16A modular sockets if possible.',
      'time': '10:20 AM',
      'type': 'text',
    },
    {
      'isMe': false,
      'text': 'Sure sir, I am carrying standard Havells 16A modular sockets.',
      'time': '10:21 AM',
      'type': 'text',
    },
    {
      'isMe': true,
      'text': 'Great! Here is the photo of the damaged switchboard.',
      'time': '10:22 AM',
      'type': 'image',
    },
    {
      'isMe': false,
      'text': 'Understood. I am on my way, reaching in ~10-12 mins.',
      'time': '10:24 AM',
      'type': 'text',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    setState(() {
      _messages.add({
        'isMe': true,
        'text': _messageController.text.trim(),
        'time': '10:26 AM',
        'type': 'text',
      });
      _messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                  child: Icon(LucideIcons.user, size: 24, color: AppColors.textPrimary),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: AppColors.green600,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ramesh_kumar'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                  SizedBox(height: 1),
                  Text('electrician_online'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.green600, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.phone, color: AppColors.textPrimary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('dialing_ramesh_kumar_91_9876543210'.tr(context)), backgroundColor: AppColors.green600),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Messages List ─────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isMe = msg['isMe'] as bool;
                  return _buildChatBubble(msg, isMe);
                },
              ),
            ),

            // ── Typing Indicator ──────────────────────────────────────
            Padding(
              padding: EdgeInsets.only(left: 20, bottom: 6),
              child: Row(
                children: [
                  Text('ramesh_is_typing'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate400, fontStyle: FontStyle.italic)),
                  SizedBox(width: 4),
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.slate400),
                  ),
                ],
              ),
            ),

            // ── Message Input Bar ─────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, -2)),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.sentiment_satisfied_alt_rounded, color: AppColors.slate500),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('emoji_picker_opened'.tr(context))),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(LucideIcons.paperclip, color: AppColors.slate500),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('select_photo_or_file_to'.tr(context))),
                      );
                    },
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.slate100,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        style: TextStyle(fontSize: 14, color: AppColors.slate900),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(fontSize: 14, color: AppColors.slate400),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Icon(LucideIcons.send, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(Map<String, dynamic> msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            if (!isMe)
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (msg['type'] == 'image') ...[
              Container(
                height: 140,
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: AppColors.sky100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(LucideIcons.image, color: AppColors.accentSky, size: 48),
              ),
            ] else ...[
              Text(
                msg['text'] as String,
                style: TextStyle(
                  fontSize: 14,
                  color: isMe ? Colors.white : AppColors.slate900,
                  height: 1.4,
                ),
              ),
            ],
            SizedBox(height: 4),
            Text(
              msg['time'] as String,
              style: TextStyle(
                fontSize: 10,
                color: isMe ? AppColors.primaryTint : AppColors.slate400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
