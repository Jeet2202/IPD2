// File:
// lib/customer/services/service_faq_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class ServiceFaqScreen extends StatefulWidget {
  const ServiceFaqScreen({super.key});

  @override
  State<ServiceFaqScreen> createState() => _ServiceFaqScreenState();
}

class _ServiceFaqScreenState extends State<ServiceFaqScreen> {
  final TextEditingController _faqSearchController = TextEditingController();
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'General',
    'Pricing & Payment',
    'Booking & Cancellation',
    'Warranty & Safety',
  ];

  final List<Map<String, String>> _faqs = [
    {
      'category': 'General',
      'question': 'How are Ally service professionals verified?',
      'answer': 'All professionals undergo background checks, government ID verification, and practical skills test before joining Ally.',
    },
    {
      'category': 'Pricing & Payment',
      'question': 'What if the final bill exceeds the estimated price?',
      'answer': 'Our professionals strictly follow standardized rate cards. Any extra spare parts required will be quoted and approved by you beforehand.',
    },
    {
      'category': 'Warranty & Safety',
      'question': 'Is there any service warranty provided?',
      'answer': 'Yes! We offer a 30-day service guarantee. If the same issue recurs within 30 days, we will fix it completely free of charge.',
    },
    {
      'category': 'Booking & Cancellation',
      'question': 'Can I reschedule or cancel my booking?',
      'answer': 'You can reschedule or cancel your booking for free up to 2 hours before the scheduled time slot.',
    },
    {
      'category': 'Pricing & Payment',
      'question': 'What payment modes are supported?',
      'answer': 'We support UPI (GPay, PhonePe, Paytm), Credit/Debit Cards, Net Banking, and Cash on Delivery.',
    },
    {
      'category': 'General',
      'question': 'What is an Inspection Booking?',
      'answer': 'If you are unsure of the exact issue, book an Inspection. A pro will visit, diagnose the problem, and provide a full estimate before starting repair.',
    },
  ];

  @override
  void dispose() {
    _faqSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFaqs = _faqs.where((faq) {
      final matchesCat = _selectedCategory == 'All' || faq['category'] == _selectedCategory;
      final matchesQuery = faq['question']!.toLowerCase().contains(_faqSearchController.text.toLowerCase()) ||
          faq['answer']!.toLowerCase().contains(_faqSearchController.text.toLowerCase());
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('frequently_asked_questions'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── FAQ Search Bar ──────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slate200, width: 1.5),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: TextField(
                  controller: _faqSearchController,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(fontSize: 14, color: AppColors.slate900),
                  decoration: const InputDecoration(
                    hintText: 'Search questions or keywords...',
                    hintStyle: TextStyle(fontSize: 14, color: AppColors.slate400),
                    prefixIcon: Icon(LucideIcons.search, color: AppColors.primary, size: 20),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              SizedBox(height: 16),

              // ── Category Filter Chips ────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = cat == _selectedCategory;
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(cat),
                        selected: isSelected,
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.slate600,
                        ),                        selectedColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.slate200),
                        ),
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),

              SizedBox(height: 24),

              // ── Expandable FAQ Cards List ────────────────────────────
              if (filteredFaqs.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('no_matching_questions_found'.tr(context),
                      style: TextStyle(fontSize: 14, color: AppColors.slate500),
                    ),
                  ),
                )
              else
                ...filteredFaqs.map((faq) => _buildFaqCard(faq)),

              SizedBox(height: 28),

              // ── Still Need Help Card ─────────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Column(
                  children: [
                    Icon(LucideIcons.headset, size: 42, color: AppColors.primary),
                    SizedBox(height: 12),
                    Text('still_have_questions'.tr(context),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
                    ),
                    SizedBox(height: 6),
                    Text('our_customer_support_team_is'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.slate600, height: 1.4),
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        label: Text('contact_support'.tr(context), style: TextStyle(fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqCard(Map<String, String> faq) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.slate500,
          tilePadding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          title: Text(
            faq['question']!,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  faq['answer']!,
                  style: TextStyle(fontSize: 14, color: AppColors.slate600, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
