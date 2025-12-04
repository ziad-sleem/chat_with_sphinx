import 'package:flutter/material.dart';

class MyFloatingActionButton extends StatelessWidget {
  const MyFloatingActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: null,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: const Text("  Chat with AI"),
      ),
    );
  }
}
