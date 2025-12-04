import 'package:flutter/material.dart';

class MyTextFormField extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final String emailOrPasswordOrUserOrMessage;
  final FocusNode? focusNode;
  const MyTextFormField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.emailOrPasswordOrUserOrMessage, this.focusNode,
  });

  @override
  State<MyTextFormField> createState() => _MyTextFormFieldState();
}

class _MyTextFormFieldState extends State<MyTextFormField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPassword = widget.emailOrPasswordOrUserOrMessage == 'password';
    return TextFormField(
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter ${widget.emailOrPasswordOrUserOrMessage}';
        }
        if (widget.emailOrPasswordOrUserOrMessage == 'email') {
          // Robust email regex
          final emailRegex = RegExp(
            r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
          );
          if (!emailRegex.hasMatch(value)) {
            return 'Please enter a valid email address';
          }
        } else if (widget.emailOrPasswordOrUserOrMessage == 'password') {
          // Password: min 8 chars, can be only numbers or any characters
          if (value.length < 8) {
            return 'Password must be at least 8 characters';
          }
        } else if (widget.emailOrPasswordOrUserOrMessage == 'user') {
          if (value.isEmpty) {
            return 'Please enter an user name';
          }
        }
        return null;
      },
      controller: widget.controller,
      obscureText: isPassword ? _obscurePassword : false,
      decoration: InputDecoration(
        fillColor: colorScheme.secondary,
        hintText: widget.hintText,

        hintStyle: TextStyle(color: colorScheme.primary),
        prefixIcon: widget.emailOrPasswordOrUserOrMessage == 'email'
            ? Icon(Icons.email)
            : widget.emailOrPasswordOrUserOrMessage == 'password'
            ? Icon(Icons.password_outlined)
            : widget.emailOrPasswordOrUserOrMessage == 'user'
            ? Icon(Icons.person)
            : widget.emailOrPasswordOrUserOrMessage == "message"
            ? Icon(Icons.message_outlined)
            : Icon(Icons.error),

        prefixIconColor: colorScheme.primary,
        filled: true,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(20), // adjust as needed
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(16),
        ),
        // Add show/hide password icon for password fields
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: colorScheme.inversePrimary,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              )
            : null,
      ),
    );
  }
}
