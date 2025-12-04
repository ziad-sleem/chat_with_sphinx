import 'package:chat_with_sphinx/features/settings/presentation/pages/setting_page.dart';
import 'package:flutter/material.dart';

class MyPopUpMenu extends StatelessWidget {
  const MyPopUpMenu({super.key});

  @override
  Widget build(BuildContext context) {
    

    return PopupMenuButton(
      onSelected: (value) {
        if (value == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SettingPage()),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 1, child: Text("Setting")),
      ],
    );
  }
}
