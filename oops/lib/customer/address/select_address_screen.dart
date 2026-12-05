// File: lib/customer/address/select_address_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../models/address_model.dart';
import '../../services/address_service.dart';
import '../../services/api_service.dart';
import '../../l10n/app_translations.dart';

class SelectAddressScreen extends StatefulWidget {
  const SelectAddressScreen({super.key});

  @override
  State<SelectAddressScreen> createState() => _SelectAddressScreenState();
}

class _SelectAddressScreenState extends State<SelectAddressScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<AddressModel> _savedAddresses = [];
  int _selectedIndex = 0;

  static const _blue = AppColors.primary;
  static const _darkText = AppColors.slate900;
  static const _mutedText = AppColors.slate500;
  static const _border = AppColors.slate200;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await AddressService.instance.listAddresses();
      if (!mounted) return;
      setState(() {
        _savedAddresses = list;
        _isLoading = false;
        // Select default address if available
        if (list.isNotEmpty) {
          final defaultIdx = list.indexWhere((a) => a.isDefault);
          _selectedIndex = defaultIdx >= 0 ? defaultIdx : 0;
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load saved addresses. Please try again.';
      });
    }
  }

  Future<void> _navigateToAddAddress() async {
    final result = await Navigator.pushNamed(context, AppRoutes.addAddress);
    if (result == true && mounted) {
      _loadAddresses();
    }
  }

  void _confirmSelection() {
    if (_savedAddresses.isEmpty || _selectedIndex >= _savedAddresses.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('please_select_or_add_a'.tr(context))),
      );
      return;
    }
    final selected = _savedAddresses[_selectedIndex];
    Navigator.pop(context, selected);
  }

  IconData _getLabelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return LucideIcons.house;
      case 'office':
        return LucideIcons.briefcase;
      default:
        return LucideIcons.mapPin;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0.5,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: _darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('select_address'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.mapPinPlus, color: _blue),
            onPressed: _navigateToAddAddress,
          ),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadAddresses,
            color: _blue,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('saved_addresses'.tr(context),
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText, letterSpacing: -0.4),
                            ),
                            GestureDetector(
                              onTap: _navigateToAddAddress,
                              child: Row(
                                children: [
                                  Icon(LucideIcons.plus, size: 18, color: _blue),
                                  SizedBox(width: 4),
                                  Text('add_new'.tr(context),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _blue),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 16),

                        if (_isLoading)
                          _buildLoadingView()
                        else if (_errorMessage != null)
                          _buildErrorView()
                        else if (_savedAddresses.isEmpty)
                          _buildEmptyView()
                        else
                          _buildAddressList(),

                        SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Confirm Button
          if (!_isLoading && _savedAddresses.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, -4)),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _confirmSelection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text('confirm_address'.tr(context),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          margin: EdgeInsets.only(bottom: 14),
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.red50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.red200),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.circleAlert, color: AppColors.errorDark, size: 36),
          SizedBox(height: 10),
          Text(
            _errorMessage ?? 'Unable to load addresses.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _mutedText),
          ),
          SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _loadAddresses,
            icon: Icon(LucideIcons.refreshCw, size: 16),
            label: Text('try_again'.tr(context)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.mapPinOff, size: 48, color: _blue),
          SizedBox(height: 12),
          Text('no_saved_addresses_found'.tr(context),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _darkText),
          ),
          SizedBox(height: 6),
          Text('please_add_a_service_address'.tr(context),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _mutedText),
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _navigateToAddAddress,
            icon: Icon(LucideIcons.mapPinPlus, size: 18),
            label: Text('add_new_address'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressList() {
    return Column(
      children: List.generate(_savedAddresses.length, (index) {
        final addr = _savedAddresses[index];
        final isSelected = index == _selectedIndex;

        return GestureDetector(
          onTap: () => setState(() => _selectedIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: EdgeInsets.only(bottom: 14),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? _blue : _border,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected ? _blue.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Radio<int>(
                  value: index,
                  groupValue: _selectedIndex,
                  activeColor: _blue,
                  onChanged: (val) => setState(() => _selectedIndex = val!),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(_getLabelIcon(addr.label), size: 18, color: _blue),
                          SizedBox(width: 8),
                          Text(
                            addr.label,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _darkText),
                          ),
                          if (addr.isDefault) ...[
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.green100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('default'.tr(context),
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green600),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        '${addr.fullName} • ${addr.phone}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _darkText),
                      ),
                      SizedBox(height: 4),
                      Text(
                        addr.shortAddress,
                        style: TextStyle(fontSize: 13, color: _mutedText, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
