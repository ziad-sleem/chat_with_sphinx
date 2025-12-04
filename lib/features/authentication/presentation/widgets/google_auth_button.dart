import 'package:flutter/material.dart';

class GoogleAuthButton extends StatelessWidget {
  final void Function() onTap;
  const GoogleAuthButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.login),
      label: const Text('Sign in with Google'),
    );
  }
}
