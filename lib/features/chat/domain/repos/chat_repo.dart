import 'package:cloud_firestore/cloud_firestore.dart';

abstract class ChatRepo {
  Future<void> sendMessage(String receiverId, message);
  Stream<QuerySnapshot> getMessages(String userID, otherUserID);

}
