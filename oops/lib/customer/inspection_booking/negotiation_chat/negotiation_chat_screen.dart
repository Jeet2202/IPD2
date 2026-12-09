// File:
// lib/customer/inspection_booking/negotiation_chat/negotiation_chat_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class NegotiationChatScreen extends StatefulWidget {
  const NegotiationChatScreen({super.key});

  @override
  State<NegotiationChatScreen> createState() => _NegotiationChatScreenState();
}

class _NegotiationChatScreenState extends State<NegotiationChatScreen> {
  final TextEditingController _msgController = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {
      'isMe': false,
      'text': 'Hello Sir! I have submitted the diagnostic quotation of ₹5,200 for replacing the main DB box & rewiring.',
      'time': '10:42 AM',
    },
    {
      'isMe': true,
      'text': 'Hi Sunil, ₹5,200 feels slightly high. Is it possible to adjust the labor charges?',
      'time': '10:44 AM',
    },
    {
      'isOffer': true,
      'customerOffer': '₹4,500',
      'workerOffer': '₹5,200',
      'platformEstimate': '₹4,850',
      'time': '10:45 AM',
    },
    {
      'isMe': false,
      'text': 'I can offer a revised rate of ₹4,850 by using direct wholesale Havells parts!',
      'time': '10:46 AM',
    },
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryTint,
              child: Icon(LucideIcons.hardHat, color: AppColors.textPrimary, size: 22),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('sunil_verma'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                Text('online_price_negotiation'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.green600, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Chat List ────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];

                if (msg['isOffer'] == true) {
                  return _buildOfferComparisonCard(msg);
                }

                final isMe = msg['isMe'] == true;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 18 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 18),
                      ),
                      border: isMe ? null : Border.all(color: AppColors.slate200),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text'] as String,
                          style: TextStyle(fontSize: 13, color: isMe ? Colors.white : AppColors.slate900, height: 1.4),
                        ),
                        SizedBox(height: 4),
                        Text(
                          msg['time'] as String,
                          style: TextStyle(fontSize: 10, color: isMe ? AppColors.primaryTint : AppColors.slate400),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Negotiation Action Bar ─────────────────────────────────
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _messages.add({
                          'isMe': true,
                          'text': 'I would like to offer ₹4,700 for the entire DB replacement & wiring.',
                          'time': 'Just now',
                        });
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('counter_4700'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.repairConfirmation),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green600,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('accept_4850'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),

          // ── Text Input Field ─────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(LucideIcons.paperclip, color: AppColors.slate500),
                  onPressed: () {},
                ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _msgController,
                      decoration: const InputDecoration(
                        hintText: 'Type your message or offer...',
                        hintStyle: TextStyle(fontSize: 13, color: AppColors.slate400),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    icon: Icon(LucideIcons.send, color: Colors.white, size: 18),
                    onPressed: () {
                      final text = _msgController.text.trim();
                      if (text.isNotEmpty) {
                        setState(() {
                          _messages.add({
                            'sender': 'customer',
                            'text': text,
                            'time': 'Just now',
                            'isCounterOffer': false,
                          });
                          _msgController.clear();
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferComparisonCard(Map<String, dynamic> msg) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBorder),
        boxShadow: [
          BoxShadow(color: AppColors.textPrimary.withOpacity(0.06), blurRadius: 12),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('negotiation_status'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(msg['time'] as String, style: TextStyle(fontSize: 10, color: AppColors.slate400)),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPriceColumn('Your Offer', msg['customerOffer'] as String, AppColors.slate900),
              _buildPriceColumn('Sunil\'s Offer', msg['workerOffer'] as String, AppColors.error),
              _buildPriceColumn('Fair Estimate', msg['platformEstimate'] as String, AppColors.green600),
            ],
          ),
          SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.repairConfirmation),
              icon: Icon(LucideIcons.circleCheck, size: 18),
              label: Text('accept_offer_start_repair'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceColumn(String label, String val, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.slate500)),
        SizedBox(height: 4),
        Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
