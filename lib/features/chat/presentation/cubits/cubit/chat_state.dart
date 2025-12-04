part of 'chat_cubit.dart';

sealed class ChatState {}

final class ChatInitial extends ChatState {}

final class ChatLoaded extends ChatState {
  final Stream<QuerySnapshot<Object?>> stream;

  ChatLoaded({required this.stream});
}

final class ChatError extends ChatState {
  final String message;
  ChatError({required this.message});
}
