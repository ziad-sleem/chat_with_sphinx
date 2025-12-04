import 'package:flutter/material.dart';

class MyAppBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const MyAppBar({super.key, required this.title, required this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(title: Text(title), actions: actions);
  }
}
