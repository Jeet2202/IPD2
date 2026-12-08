// File: lib/worker/earnings/transaction_details/transaction_details_screen.dart
//
// This screen used to display sample (invented) data. It now shows an honest
// "coming soon" page until it is connected to real backend data. The class and
// route are kept so existing navigation keeps working.

import 'package:flutter/material.dart';
import '../../widgets/coming_soon_view.dart';

class WorkerTransactionDetailsScreen extends StatelessWidget {
  const WorkerTransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const WorkerComingSoonScreen(titleKey: 'earnings');
}
