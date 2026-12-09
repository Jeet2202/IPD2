// File: lib/worker/support/report_issue/report_issue_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class WorkerReportIssueScreen extends StatefulWidget {
  const WorkerReportIssueScreen({super.key});

  @override
  State<WorkerReportIssueScreen> createState() =>
      _WorkerReportIssueScreenState();
}

class _WorkerReportIssueScreenState extends State<WorkerReportIssueScreen> {
  String _selectedJob = '#JOB-8821 (Sunil Verma - Dwarka)';
  String _selectedCategory = 'Customer Payment Dispute';
  String _priority = 'High';

  final List<String> _jobs = [
    '#JOB-8821 (Sunil Verma - Dwarka)',
    '#JOB-8814 (Anita Sharma - Saket)',
    'General Partner Account Issue',
  ];

  final List<String> _categories = [
    'Customer Payment Dispute',
    'Customer No-Show / Unreachable',
    'Safety / Security Incident',
    'App Technical Bug',
    'Escrow Release Delay',
  ];

  final List<String> _priorities = ['Normal', 'High', 'Urgent'];

  final _subjectController = TextEditingController(text: 'Escrow payment not released after work sign-off');
  final _descriptionController = TextEditingController(
      text: 'Completed MCB repair on time. Customer acknowledged work done on site, but hasn\'t clicked sign-off button on app.');

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Report an Issue / Dispute',
          style: TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Associated Booking Selector
              _buildFieldLabel('Associated Booking ID'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
 isExpanded: true,
                value: _selectedJob,
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.briefcase,
                      color: AppColors.slate500),
                  filled: true,
                  fillColor: AppColors.slate50,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
                items: _jobs.map((j) {
                  return DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 13)));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedJob = val);
                },
              ),

              const SizedBox(height: 18),

              // Issue Category
              _buildFieldLabel('Issue Category'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
 isExpanded: true,
                value: _selectedCategory,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.category_outlined,
                      color: AppColors.slate500),
                  filled: true,
                  fillColor: AppColors.slate50,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
                items: _categories.map((c) {
                  return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),

              const SizedBox(height: 18),

              // Priority Selector
              _buildFieldLabel('Urgency Level'),
              const SizedBox(height: 8),
              Row(
                children: _priorities.map((p) {
                  final isSelected = _priority == p;
                  final color = p == 'Urgent'
                      ? AppColors.error
                      : (p == 'High'
                          ? AppColors.warning
                          : AppColors.primary);

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _priority = p),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withOpacity(0.12)
                              : AppColors.slate50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? color : AppColors.slate200,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            p,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? color : AppColors.slate600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              // Subject Line
              _buildFieldLabel('Summary / Subject Line'),
              const SizedBox(height: 8),
              _buildTextField(_subjectController, 'Brief title of problem...'),

              const SizedBox(height: 18),

              // Detailed Description
              _buildFieldLabel('Detailed Problem Description'),
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Explain the issue with timestamps...',
                  filled: true,
                  fillColor: AppColors.slate50,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.slate200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Submit Ticket Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Support Ticket Submitted Successfully!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                    Navigator.pushReplacementNamed(
                        context, '/worker/support/ticket-history');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Submit Ticket to Partner Desk',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.slate700,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.slate50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
