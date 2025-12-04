abstract class UsersRepo {
  //! get all users stream
  Stream<List<Map<String, dynamic>>> getUserStream();

  //! get all users stream except blocked users
  Stream<List<Map<String, dynamic>>> getAllUsersStreamExcludingBlockedUser();

  //! report user
  Future<void> reportUser(String messageId, String userId);

  //! block user
  Future<void> blockUser(String userId);

  //! unblock user
  Future<void> unBlockUser(String userId);

  //! get blocked users stream
  Stream<List<Map<String, dynamic>>> getBlockedUsersStream(String userId);
}
