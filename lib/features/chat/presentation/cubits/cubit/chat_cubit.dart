import 'package:chat_with_sphinx/features/chat/data/firebase_chat_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());

  final FirebaseChatRepo chatRepository = FirebaseChatRepo();

  // send message
  Future<void> sendMessage({
    required String message,
    required String receiverId,
    required String userID,
    required String otherUserID,
  }) async {
    try {
      await chatRepository.sendMessage(receiverId, message);
      // Don't emit new state, let the existing stream handle updates
    } catch (e) {
      emit(ChatError(message: e.toString()));
    }
  }

  void getMessages({required String userID, required String otherUserID}) {
    try {
      final stream = chatRepository.getMessages(userID, otherUserID);
      emit(ChatLoaded(stream: stream));
    } catch (e) {
      emit(ChatError(message: e.toString()));
    }
  }
}
