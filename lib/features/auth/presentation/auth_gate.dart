import 'package:flutter/material.dart';

import 'welcome_page.dart';

/// Simple auth gate – later can be replaced with real auth state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const WelcomePage();
  }
}

