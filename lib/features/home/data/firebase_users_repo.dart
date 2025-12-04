import 'package:chat_with_sphinx/core/repos/firebase_services.dart';
import 'package:chat_with_sphinx/features/authentication/data/firebase_auth_repo.dart';
import 'package:chat_with_sphinx/features/authentication/domain/repos/auth_repo.dart';
import 'package:chat_with_sphinx/features/home/domain/repos/users_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseUsersRepo implements UsersRepo {
  final MyFirestoreServices _firestoreServices = MyFirestoreServices.instance;
  final AuthRepo authRepo = FirebaseAuthRepo();
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;

  //! get all users
  @override
  Stream<List<Map<String, dynamic>>> getUserStream() {
    return _firestoreServices.collectionStream(
      path: "Users",
      builder: (data, documentId) {
        // Ensure each user map includes its Firestore document ID as userId
        return {...data, 'userId': data['userId'] ?? documentId};
      },
    );
  }

  @override
  Future<void> reportUser(String messageId, String userId) async {
    final currentUser = authRepo.getCurrntUserInfo()!.uid;
    final Map<String, dynamic> report = {
      'reportedBy': currentUser,
      'messageId': messageId,
      'messageOwnerId': userId,
      'timeStamp': FieldValue.serverTimestamp(),
    };
    await firebaseFirestore.collection("Reports").add(report);
  }

  @override
  Future<void> blockUser(String userId) async {
    final currentUser = authRepo.getCurrntUserInfo()!.uid;
    await firebaseFirestore
        .collection("Users")
        .doc(currentUser)
        .collection("BlockedUsers")
        .doc(userId)
        .set({});
  }

  @override
  Future<void> unBlockUser(String userId) async {
    final currentUser = authRepo.getCurrntUserInfo()!.uid;
    await firebaseFirestore
        .collection("Users")
        .doc(currentUser)
        .collection("BlockedUsers")
        .doc(userId)
        .delete();
  }

  @override
  Stream<List<Map<String, dynamic>>> getBlockedUsersStream(uid) {
    final currentUser = authRepo.getCurrntUserInfo()!.uid;

    return _firestoreServices.collectionStream(
      path: "Users/$currentUser/BlockedUsers/",
      builder: (data, documentId) {
        return {...data, 'userId': data['userId'] ?? documentId};
      },
    );
  }

  @override
  Stream<List<Map<String, dynamic>>> getAllUsersStreamExcludingBlockedUser() {
    final currentUserId = authRepo.getCurrntUserInfo()!.uid;
    final currentUserEmail = authRepo.getCurrntUserInfo()!.email;

    return firebaseFirestore
        .collection("Users")
        .doc(currentUserId)
        .collection("BlockedUsers")
        .snapshots()
        .asyncMap((snapShot) async {
          // get blocked user ids
          final blockUserIds = snapShot.docs.map((doc) => doc.id).toList();
          // get all users
          final userSnapShot = await firebaseFirestore
              .collection("Users")
              .get();

          // return as stream list
          return userSnapShot.docs
              .where(
                (doc) =>
                    doc.data()['email'] != currentUserEmail &&
                    !blockUserIds.contains(doc.id),
              )
              .map((doc) => doc.data())
              .toList();
        });
  }
}
