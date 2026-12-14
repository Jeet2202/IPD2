import 'package:flutter/material.dart';

import 'ally_logo.dart';

/// Full-screen loading indicator (branded: the Ally bridge draws itself).
class AppLoader extends StatelessWidget {
  final String? message;
  const AppLoader({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(child: AllyLoader(size: 52, message: message));
  }
}
