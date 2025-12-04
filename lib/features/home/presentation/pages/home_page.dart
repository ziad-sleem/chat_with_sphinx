import 'package:chat_with_sphinx/core/widgets/my_app_bar.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/cubits/auth_state_management/auth_cubit.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/cubits/auth_state_management/auth_state.dart';
import 'package:chat_with_sphinx/features/chat/presentation/pages/chat_page.dart';
import 'package:chat_with_sphinx/features/home/presentation/cubits/homeCubit/home_cubit.dart';
import 'package:chat_with_sphinx/features/chat/presentation/cubits/cubit/chat_cubit.dart';
import 'package:chat_with_sphinx/features/home/presentation/widgets/my_floating_action_button.dart';
import 'package:chat_with_sphinx/features/home/presentation/widgets/my_pop_up_menu.dart';
import 'package:chat_with_sphinx/features/home/presentation/widgets/my_search_bar.dart';
import 'package:chat_with_sphinx/features/home/presentation/widgets/user_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Fetch users when the page is first initialized.
    context.read<HomeCubit>().getUsersExceptBlockedUsers();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      floatingActionButton: const MyFloatingActionButton(),
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: MyAppBar(title: 'Chat With Sphinx', actions: [MyPopUpMenu()]),
      ),
      body: Column(
        children: [
          //! search bar
          const MySearchBar(),

          SizedBox(height: size.height * 0.01),

          //! list of users
          Expanded(
            child: BlocBuilder<HomeCubit, HomeState>(
              // By default, BlocBuilder rebuilds for all state changes.
              // This is fine here, but buildWhen can be used for optimization
              // if you have states that shouldn't trigger a UI rebuild.
              // buildWhen: (previous, current) => current is! HomeInitial,
              builder: (context, state) {
                if (state is HomeLoading) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }

                if (state is HomeLoaded) {
                  // It's better to get the current user ID once outside the StreamBuilder
                  // to avoid re-evaluating it on every stream emission.
                  final authState = context.watch<AuthCubit>().state;
                  final currentUserId = (authState is Authenticated)
                      ? authState.user.userId
                      : null;
                  return BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, authState) {
                      return StreamBuilder<List<Map<String, dynamic>>>(
                        stream: state.users,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: Text('Error: ${snapshot.error}'),
                            );
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator.adaptive(),
                            );
                          }

                          final allUsers = snapshot.data ?? [];

                          final otherUsers = allUsers.where((user) {
                            return user['userId'] != currentUserId;
                          }).toList();

                          if (otherUsers.isEmpty) {
                            return const Center(
                              child: Text('No other users found'),
                            );
                          }

                          return ListView.builder(
                            itemCount: otherUsers.length,
                            itemBuilder: (context, index) {
                              final user = otherUsers[index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: UserWidget(
                                  user: user,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BlocProvider(
                                          create: (context) => ChatCubit(),
                                          child: ChatPage(
                                            senderName: user['name'],
                                            receivedEmail: user['email'],
                                            receiverID: user['userId'],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                }

                if (state is HomeError) {
                  return Center(child: Text('Error: ${state.error}'));
                }

                // This handles the HomeInitial state and any other unhandled states.
                return const Center(
                  child: Text('Welcome! Users will appear here.'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/*
  I've removed the large Text widget containing your to-do list.
  It's great for planning but should be kept in comments or a separate
  project planning document, not rendered in the UI for your users.
*/
