import 'package:chat_with_sphinx/core/widgets/my_app_bar.dart';
import 'package:chat_with_sphinx/features/authentication/data/firebase_auth_repo.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/widgets/my_text_field.dart';
import 'package:chat_with_sphinx/features/chat/presentation/cubits/cubit/chat_cubit.dart';
import 'package:chat_with_sphinx/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:chat_with_sphinx/features/chat/data/firebase_chat_repo.dart';
import 'package:chat_with_sphinx/features/home/presentation/cubits/homeCubit/home_cubit.dart';
import 'package:chat_with_sphinx/features/home/presentation/pages/home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatefulWidget {
  final String receivedEmail;
  final String receiverID;
  final String senderName;

  const ChatPage({
    super.key,
    required this.receivedEmail,
    required this.receiverID,
    required this.senderName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // text controller
  final TextEditingController _messageController = TextEditingController();

  // chat and auth services
  final FirebaseChatRepo chatRepository = FirebaseChatRepo();

  final FirebaseAuthRepo firebaseAuthRepo = FirebaseAuthRepo();

  void sendMessage(ChatCubit cubit) async {
    // if there is something inside the textField
    if (_messageController.text.isNotEmpty) {
      String messageText = _messageController.text;
      String senderID = firebaseAuthRepo.getCurrntUserInfo()!.uid;

      // Clear the text field immediately for better UX
      _messageController.clear();

      // send the message using cubit
      await cubit.sendMessage(
        message: messageText,
        receiverId: widget.receiverID,
        userID: senderID,
        otherUserID: widget.receiverID,
      );
    }
  }

  // for textfield focus
  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // add listener to focus node
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        // cause a delay so that the keyboard  has time to show up
        // then the amount of remaining space will be calculated
        // then scroll down
        Future.delayed(const Duration(milliseconds: 500), scrollDown);
      }
    });

    // Load messages once when the page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatCubit = context.read<ChatCubit>();
      String senderID = firebaseAuthRepo.getCurrntUserInfo()!.uid;
      chatCubit.getMessages(userID: senderID, otherUserID: widget.receiverID);

      // Scroll to bottom after messages are loaded
      Future.delayed(const Duration(milliseconds: 50), () {
        scrollToBottom();
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
    myFocusNode.dispose();
    _messageController.dispose();
  }

  // scroll controller
  final ScrollController _scrollController = ScrollController();

  void scrollDown() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  // build message list
  Widget _buildMessageList(ColorScheme colorScheme) {
    String senderID = firebaseAuthRepo.getCurrntUserInfo()!.uid;
    final chatCubit = context.read<ChatCubit>();

    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        if (state is ChatError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Error: ${state.message}"),
                ElevatedButton(
                  onPressed: () {
                    chatCubit.getMessages(
                      userID: senderID,
                      otherUserID: widget.receiverID,
                    );
                  },
                  child: Text("Retry"),
                ),
              ],
            ),
          );
        }

        if (state is ChatLoaded) {
          return StreamBuilder<QuerySnapshot>(
            stream: state.stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator.adaptive());
              } else {
                // Auto-scroll to bottom when new messages arrive
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Future.delayed(const Duration(milliseconds: 100), () {
                    scrollToBottom();
                  });
                });

                return ListView(
                  controller: _scrollController,
                  children: snapshot.data!.docs
                      .map((doc) => _buildMessageItem(doc, colorScheme))
                      .toList(),
                );
              }
            },
          );
        }

        // Initial state - show loading
        if (state is ChatInitial) {
          return Center(child: CircularProgressIndicator.adaptive());
        }

        return Center(child: CircularProgressIndicator.adaptive());
      },
    );
  }

  // build message item
  Widget _buildMessageItem(DocumentSnapshot doc, ColorScheme colorScheme) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    // if current user
    bool isCurrentUser =
        data['senderID'] == firebaseAuthRepo.getCurrntUserInfo()!.uid;

    // align message to the left or right
    Alignment alignment = isCurrentUser
        ? Alignment.centerRight
        : Alignment.centerLeft;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.all(10),
      child: ChatBubble(
        message: data['message'],
        isCurrentUser: isCurrentUser,
        messageId: doc.id,
        userId: data['senderID'],
      ),
    );
  }

  // buid message input
  Widget _buildUserInput() {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 10),
          child: Row(
            children: [
              // text field
              Expanded(
                child: MyTextFormField(
                  focusNode: myFocusNode,
                  controller: _messageController,
                  hintText: "Message",
                  emailOrPasswordOrUserOrMessage: "message",
                ),
              ),
              IconButton(
                onPressed: () => sendMessage(context.read<ChatCubit>()),
                icon: Icon(Icons.send),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(50),
        child: MyAppBar(title: widget.senderName, actions: []),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: colorScheme.errorContainer.withOpacity(0.5),
            ),
            margin: EdgeInsets.all(8),
            child: Text(
              "All your chats are not safe, i will read it anyway 👀 !!",
            ),
          ),
          Expanded(child: _buildMessageList(colorScheme)),
          Padding(padding: const EdgeInsets.all(8.0), child: _buildUserInput()),
        ],
      ),
    );
  }
}
