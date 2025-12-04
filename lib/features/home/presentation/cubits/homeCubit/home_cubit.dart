import 'package:chat_with_sphinx/features/home/data/firebase_users_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final FirebaseUsersRepo firebaseUsersRepo = FirebaseUsersRepo();
  //! get all users
  void getUsers() {
    emit(HomeLoading());
    final users = firebaseUsersRepo.getUserStream();
    emit(HomeLoaded(users: users));
  }

  //! get all users except blocked users
  void getUsersExceptBlockedUsers() {
    emit(HomeLoading());
    final users = firebaseUsersRepo.getAllUsersStreamExcludingBlockedUser();
    emit(HomeLoaded(users: users));
  }

  // users functions
  //! report user
    Future<void> reportUser(String messageId, String userId) async {
      try {
        await firebaseUsersRepo.reportUser(messageId, userId);
      } catch (e) {
        emit(HomeError(error: e.toString()));
      }
    }
  
    //! block user
    Future<void> blockUser(String userId) async {
      try {
        await firebaseUsersRepo.blockUser(userId);
      } catch (e) {
        emit(HomeError(error: e.toString()));
      }
    }
    
}
