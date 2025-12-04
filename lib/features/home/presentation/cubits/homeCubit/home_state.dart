part of 'home_cubit.dart';

sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeLoaded extends HomeState {
  final Stream<List<Map<String, dynamic>>> users;

  HomeLoaded({required this.users});
}



final class HomeError extends HomeState {
  final String error;

  HomeError({required this.error});
}
