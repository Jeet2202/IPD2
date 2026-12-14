// File: lib/customer/support/help_support/help_support_screen.dart

import '../../../shared/navigation/bottom_nav_bar.dart';
import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/routes/app_routes.dart';
import '../../../models/support_model.dart';
import '../../../services/support_service.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';
import '../../../widgets/app_loader.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final SupportService _supportService = SupportService.instance;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;

  List<FAQModel> _faqs = [];
  List<FAQModel> _filteredFaqs = [];
  SupportTicketModel? _activeTicket;
  ContactInfoModel? _contactInfo;
  SOSConfigModel? _sosConfig;

  @override
  void initState() {
    super.initState();
    _loadSupportData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSupportData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _supportService.fetchFAQs(),
        _supportService.fetchUserTickets(),
        _supportService.fetchContactInfo(),
        _supportService.fetchSOSConfig(),
      ]);

      final allFaqs = results[0] as List<FAQModel>;
      final userTickets = results[1] as List<SupportTicketModel>;
      final contact = results[2] as ContactInfoModel;
      final sos = results[3] as SOSConfigModel;

      // Find open / in_progress ticket if available
      SupportTicketModel? openTicket;
      for (final t in userTickets) {
        if (t.isOpen) {
          openTicket = t;
          break;
        }
      }
      if (openTicket == null && userTickets.isNotEmpty) {
        openTicket = userTickets.first;
      }

      setState(() {
        _faqs = allFaqs;
        _filteredFaqs = allFaqs;
        _activeTicket = openTicket;
        _contactInfo = contact;
        _sosConfig = sos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load support information. Please try again.';
      });
    }
  }

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      setState(() => _filteredFaqs = _faqs);
      return;
    }

    final q = query.toLowerCase();
    setState(() {
      _filteredFaqs = _faqs.where((faq) {
        return faq.question.toLowerCase().contains(q) ||
            faq.answer.toLowerCase().contains(q) ||
            faq.category.toLowerCase().contains(q);
      }).toList();
    });
  }

  Future<void> _makePhoneCall(String? phoneNumber) async {
    final numberToCall = (phoneNumber != null && phoneNumber.trim().isNotEmpty)
        ? phoneNumber.trim()
        : '+919579601589';
    await Clipboard.setData(ClipboardData(text: numberToCall));

    final cleanNum = numberToCall.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanNum');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
      _showSnackBar('Number $numberToCall copied to clipboard & opening dialer.');
    } catch (_) {
      _showSnackBar('Number $numberToCall copied to clipboard.');
    }
  }

  void _showSnackBar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  void _showSOSModal() {
    final sos = _sosConfig;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slate300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Icon(LucideIcons.triangleAlert, color: AppColors.error, size: 28),
                  SizedBox(width: 10),
                  Text('emergency_assistance'.tr(context),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.red800),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text('if_you_are_in_immediate'.tr(context),
                style: TextStyle(fontSize: 12, color: AppColors.slate500),
              ),
              SizedBox(height: 20),

              _EmergencyButton(
                icon: Icons.local_police_rounded,
                title: 'Police Helpline',
                number: sos?.policeHelpline ?? '112',
                color: AppColors.primaryDeep,
                onTap: () => _makePhoneCall(sos?.policeHelpline ?? '112'),
              ),
              SizedBox(height: 10),
              _EmergencyButton(
                icon: Icons.female_rounded,
                title: 'Women Helpline',
                number: sos?.womenHelpline ?? '1091',
                color: const Color(0xFFBE185D),
                onTap: () => _makePhoneCall(sos?.womenHelpline ?? '1091'),
              ),
              SizedBox(height: 10),
              _EmergencyButton(
                icon: Icons.medical_services_rounded,
                title: 'Ambulance',
                number: sos?.ambulanceHelpline ?? '108',
                color: AppColors.errorDark,
                onTap: () => _makePhoneCall(sos?.ambulanceHelpline ?? '108'),
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _activeTicket;
    final contact = _contactInfo;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
            }
          },
        ),
        title: Text('helpsupport'.tr(context).tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.textPrimary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: Icon(LucideIcons.refreshCw, color: AppColors.slate900),
            onPressed: _loadSupportData,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoader()
            : RefreshIndicator(
                onRefresh: _loadSupportData,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null) ...[
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.red50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.red300),
                          ),
                          child: Row(
                            children: [
                              Icon(LucideIcons.circleAlert, color: AppColors.errorDark),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(fontSize: 12, color: AppColors.red800),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                      ],

                      // ── Search Help Bar ──────────────────────────────────────
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.slate200),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.search, color: AppColors.textPrimary),
                            SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: _onSearchChanged,
                                decoration: const InputDecoration(
                                  hintText: 'Search help topics, FAQs, booking issues...',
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
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                icon: Icon(LucideIcons.x, size: 18, color: AppColors.slate400),
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearchChanged('');
                                },
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // ── Active Support Ticket Card ───────────────────────────
                      Text('support_ticket_admin_chat'.tr(context),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900),
                      ),
                      SizedBox(height: 12),

                      GestureDetector(
                        onTap: () {
                          if (ticket != null) {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.liveChat,
                              arguments: {'ticketId': ticket.ticketId},
                            ).then((_) => _loadSupportData());
                          } else {
                            Navigator.pushNamed(context, AppRoutes.raiseComplaint)
                                .then((_) => _loadSupportData());
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: ticket != null ? AppColors.primaryLight : AppColors.slate200,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: ticket != null ? AppColors.primaryTint : AppColors.slate100,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  ticket != null ? LucideIcons.messageCircle : Icons.add_comment_rounded,
                                  color: ticket != null ? AppColors.primary : AppColors.slate500,
                                  size: 22,
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Flexible so a long ticket id shrinks instead of
                                        // pushing the status chip off the card.
                                        Flexible(
                                          child: Text(
                                            ticket != null ? '#${ticket.ticketId}' : 'Raise a Complaint / Ticket',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.slate900,
                                            ),
                                          ),
                                        ),
                                        if (ticket != null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: ticket.isOpen ? AppColors.warningSurface : AppColors.green100,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              ticket.status.humanized,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: ticket.isOpen ? AppColors.warningDark : AppColors.green600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      ticket != null
                                          ? ticket.subject
                                          : 'Tap here to raise a ticket and chat with Ally support team.',
                                      style: TextStyle(fontSize: 12, color: AppColors.slate500),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(LucideIcons.chevronRight, size: 14, color: AppColors.slate400),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 24),

                      // ── Direct Contact Row ───────────────────────────────────
                      Text('contact_support_247'.tr(context),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900),
                      ),
                      SizedBox(height: 12),

                      IntrinsicHeight(
                        child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _ContactBox(
                              icon: LucideIcons.headset,
                              title: 'support_live_chat'.tr(context),
                              sub: 'support_chat_sub'.tr(context),
                              color: AppColors.primary,
                              onTap: () {
                                if (ticket != null) {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.liveChat,
                                    arguments: {'ticketId': ticket.ticketId},
                                  ).then((_) => _loadSupportData());
                                } else {
                                  Navigator.pushNamed(context, AppRoutes.raiseComplaint)
                                      .then((_) => _loadSupportData());
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _ContactBox(
                              icon: LucideIcons.phone,
                              title: 'support_call_us'.tr(context),
                              sub: contact?.helplinePhone ?? '1800-123-4567',
                              color: AppColors.green600,
                              onTap: () => _makePhoneCall(contact?.helplinePhone ?? '1800-123-4567'),
                            ),
                          ),
                        ],
                      ),
                      ),

                      SizedBox(height: 24),

                      // ── Emergency SOS Banner ──────────────────────────────────
                      Container(
                        padding: EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.red50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.red300),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.triangleAlert, color: AppColors.error, size: 28),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('emergency_safety_sos'.tr(context),
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.red800),
                                  ),
                                  SizedBox(height: 2),
                                  Text('immediate_assistance_for_active_safety'.tr(context),
                                    style: TextStyle(fontSize: 11, color: AppColors.red900),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: _showSOSModal,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(64, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text('sos'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // ── FAQs List ───────────────────────────────────────────
                      Text('frequently_asked_questions'.tr(context),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900),
                      ),
                      SizedBox(height: 12),

                      if (_filteredFaqs.isEmpty)
                        Container(
                          padding: EdgeInsets.all(20),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: Center(
                            child: Text('no_faqs_found_matching_your'.tr(context),
                              style: TextStyle(fontSize: 13, color: AppColors.slate500),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredFaqs.length,
                          itemBuilder: (context, index) {
                            final faq = _filteredFaqs[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.slate200),
                              ),
                              child: ExpansionTile(
                                shape: Border(),
                                title: Text(
                                  faq.question,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900),
                                ),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                                    child: Text(
                                      faq.answer,
                                      style: TextStyle(fontSize: 12, color: AppColors.slate600, height: 1.5),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
            if (index == 2) return;
            switch (index) {
              case 0:
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
                }
                break;
              case 1:
                Navigator.pushReplacementNamed(context, AppRoutes.myBookings);
                break;
              case 3:
                Navigator.pushReplacementNamed(context, AppRoutes.customerProfile);
                break;
            }
          },
      ),
    );
  }
}

class _ContactBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  const _ContactBox({
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Icon on top, text below: the full card width goes to the text, so the
    // helpline number and longer Hindi/Marathi labels are never cut off.
    return Semantics(
      button: true,
      label: '$title, $sub',
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.slate500),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String number;
  final Color color;
  final VoidCallback onTap;

  const _EmergencyButton({
    required this.icon,
    required this.title,
    required this.number,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        subtitle: Text(number, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
        trailing: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(LucideIcons.phone, size: 16),
          label: Text('call'.tr(context)),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
