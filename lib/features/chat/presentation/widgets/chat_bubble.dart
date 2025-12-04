import 'package:chat_with_sphinx/features/chat/presentation/widgets/chat_options.dart';
import 'package:chat_with_sphinx/features/home/presentation/cubits/homeCubit/home_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;
  final String messageId;
  final String userId;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    required this.messageId,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    // show options
    void _showOptions(BuildContext context, String messageId, String userId) {
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: SafeArea(
              child: Wrap(
                children: [
                  // report button
                  ChatOptions(
                    title: "Report",
                    icon: Icons.flag,
                    onTap: () {
                      Navigator.pop(context);
                      BlocProvider.of<HomeCubit>(
                        context,
                      ).reportUser(messageId, userId);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Message reported successfully")));
                    },
                  ),

                  // block user button
                  ChatOptions(
                    title: "Block",
                    icon: Icons.block,
                    onTap: () {
                      Navigator.pop(context);
                      BlocProvider.of<HomeCubit>(context).blockUser(userId);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User blocked successfully")));
                    },
                  ),

                  // cancel button
                  ChatOptions(
                    title: "Cancel",
                    icon: Icons.cancel,
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    // report message

    // block user

    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onLongPress: () {
        if (!isCurrentUser) {
          // show options
          _showOptions(context, messageId, userId);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isCurrentUser ? colorScheme.primary : colorScheme.secondary,
        ),
        child: Text(message),
      ),
    );
  }
}
