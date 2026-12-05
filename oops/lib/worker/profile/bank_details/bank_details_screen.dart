// File: lib/worker/profile/bank_details/bank_details_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';

class WorkerBankDetailsScreen extends StatefulWidget {
  const WorkerBankDetailsScreen({super.key});

  @override
  State<WorkerBankDetailsScreen> createState() =>
      _WorkerBankDetailsScreenState();
}

class _WorkerBankDetailsScreenState extends State<WorkerBankDetailsScreen> {
  final _accountHolderController =
      TextEditingController(text: 'Ramesh kumar');
  final _bankNameController =
      TextEditingController(text: 'State Bank of India');
  final _accountNumberController =
      TextEditingController(text: '30987654321');
  final _confirmAccountNumberController =
      TextEditingController(text: '30987654321');
  final _ifscController = TextEditingController(text: 'SBIN0001234');
  final _upiController = TextEditingController(text: 'rameshkumar@upi');

  String _payoutFrequency = 'Weekly';
  String _preferredMethod = 'Bank Transfer';
  bool _isVerified = true;

  @override
  void dispose() {
    _accountHolderController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _confirmAccountNumberController.dispose();
    _ifscController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'bank_details_payouts'.tr(context),
          style: TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.slate900),
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bank Header Illustration Card
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black10,
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.landmark,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'direct_bank_settlement'.tr(context),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'secure_automated_payouts'.tr(context),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Verification Status Banner
              if (_isVerified)
                Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.successSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.badgeCheck,
                          color: AppColors.success, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'account_status_verified'.tr(context),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald800,
                        ),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 20),

              // Preferred Payout Method Selector
              _buildFieldLabel('preferred_payout_method'.tr(context)),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildSelectCard(
                      title: 'bank_transfer'.tr(context),
                      icon: LucideIcons.landmark,
                      isSelected: _preferredMethod == 'Bank Transfer',
                      onTap: () =>
                          setState(() => _preferredMethod = 'Bank Transfer'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildSelectCard(
                      title: 'upi_vpa'.tr(context),
                      icon: LucideIcons.qrCode,
                      isSelected: _preferredMethod == 'UPI / VPA',
                      onTap: () =>
                          setState(() => _preferredMethod = 'UPI / VPA'),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Account Holder Name
              _buildFieldLabel('account_holder_name'.tr(context)),
              SizedBox(height: 8),
              _buildTextField(
                controller: _accountHolderController,
                hintText: 'as_per_bank_records'.tr(context),
                icon: LucideIcons.user,
              ),

              SizedBox(height: 18),

              // Bank Name
              _buildFieldLabel('bank_name'.tr(context)),
              SizedBox(height: 8),
              _buildTextField(
                controller: _bankNameController,
                hintText: 'eg_sbi_hdfc'.tr(context),
                icon: LucideIcons.landmark,
              ),

              SizedBox(height: 18),

              // Account Number
              _buildFieldLabel('account_number'.tr(context)),
              SizedBox(height: 8),
              _buildTextField(
                controller: _accountNumberController,
                hintText: 'enter_account_number'.tr(context),
                icon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                obscureText: true,
              ),

              SizedBox(height: 18),

              // Confirm Account Number
              _buildFieldLabel('confirm_account_number'.tr(context)),
              SizedBox(height: 8),
              _buildTextField(
                controller: _confirmAccountNumberController,
                hintText: 're_enter_account_number'.tr(context),
                icon: LucideIcons.lock,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: 18),

              // IFSC Code & Verify Button Row
              _buildFieldLabel('ifsc_code'.tr(context)),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _ifscController,
                      hintText: 'eg_sbin'.tr(context),
                      icon: Icons.code_rounded,
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('ifsc_verified_success'.tr(context)),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentSky,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text('verify'.tr(context)),
                  ),
                ],
              ),

              SizedBox(height: 18),

              // UPI ID (Optional)
              _buildFieldLabel('upi_id_optional'.tr(context)),
              SizedBox(height: 8),
              _buildTextField(
                controller: _upiController,
                hintText: 'upi_hint'.tr(context),
                icon: Icons.phonelink_ring_rounded,
              ),

              SizedBox(height: 24),

              // Payout Frequency Selector Card
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'payout_schedule_frequency'.tr(context),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'choose_how_often_transferred'.tr(context),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.slate500,
                      ),
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: ['Daily', 'Weekly'].map((freq) {
                        final selected = _payoutFrequency == freq;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _payoutFrequency = freq;
                              });
                            },
                            child: Container(
                              margin: EdgeInsets.only(right: 8),
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.slate300,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  freq == 'Daily'
                                      ? 'daily_instant'.tr(context)
                                      : 'weekly_mon'.tr(context),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.slate600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32),

              // Save Details Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('bank_details_saved'.tr(context)),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'save_bank_account'.tr(context),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.slate700,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: AppColors.slate400),
        prefixIcon: Icon(icon, color: AppColors.slate500),
        filled: true,
        fillColor: AppColors.slate50,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSelectCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.slate50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 20,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.slate500),
            SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.slate600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
