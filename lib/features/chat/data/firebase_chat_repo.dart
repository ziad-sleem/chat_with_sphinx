import 'package:chat_with_sphinx/features/authentication/data/firebase_auth_repo.dart';
import 'package:chat_with_sphinx/features/authentication/domain/repos/auth_repo.dart';
import 'package:chat_with_sphinx/features/chat/domain/models/message.dart';
import 'package:chat_with_sphinx/features/chat/domain/repos/chat_repo.dart';
import 'package:chat_with_sphinx/core/repos/firebase_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseChatRepo implements ChatRepo {
  final MyFirestoreServices _myFirestoreServices = MyFirestoreServices.instance;
  final AuthRepo authRepo = FirebaseAuthRepo();

 

  @override
  Future<void> sendMessage(String receiverId, message) async {
    // get current user info
    final User? currentUser = authRepo.getCurrntUserInfo();
    final currentUserID = currentUser?.uid;
    final currentUserEmail = currentUser?.email;
    final Timestamp timestamp = Timestamp.now();

    // create a new message
    if (currentUserID == null || currentUserEmail == null) {
      throw Exception('Current user ID or email is null');
    }
    Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentUserEmail,
      receiverID: receiverId,
      message: message,
      timestamp: timestamp,
    );

    // construct chat room ID for the two users (sorted to ensure uniqueness)
    List<String> ids = [currentUserID, receiverId]..sort();
    String chatRoomID = ids.join("_");

    // add message to database (create a new document in messages collection)
    await _myFirestoreServices.firestore
        .collection("chat_rooms/$chatRoomID/messages")
        .add(newMessage.toMap());
  }

  // get the message
  @override
  Stream<QuerySnapshot> getMessages(String userID, otherUserID) {
    List<String> ids = [userID, otherUserID]..sort();
    String chatRoomID = ids.join("_");
    return _myFirestoreServices.firestore
        .collection("chat_rooms/$chatRoomID/messages")
        .orderBy('timestamp', descending: false)
        .snapshots();
  }
}
