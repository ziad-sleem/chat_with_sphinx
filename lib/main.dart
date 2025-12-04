import 'package:chat_with_sphinx/core/theme/dark_mode.dart';
import 'package:chat_with_sphinx/core/theme/light_mode.dart';
import 'package:chat_with_sphinx/features/authentication/data/firebase_auth_repo.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/cubits/auth_state_management/auth_cubit.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/cubits/auth_state_management/auth_state.dart';
import 'package:chat_with_sphinx/features/authentication/presentation/pages/auth_page.dart';
import 'package:chat_with_sphinx/features/chat/presentation/cubits/cubit/chat_cubit.dart';
import 'package:chat_with_sphinx/features/home/presentation/cubits/homeCubit/home_cubit.dart';
import 'package:chat_with_sphinx/features/home/presentation/pages/home_page.dart';
import 'package:chat_with_sphinx/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  // auth repo
  final firebaseAuthRepo = FirebaseAuthRepo();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) =>
              AuthCubit(authRepo: firebaseAuthRepo)..checkAuth(),
        ),
        BlocProvider<ChatCubit>(create: (context) => ChatCubit()),
        BlocProvider<HomeCubit>(create: (context) => HomeCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: lightMode,
        darkTheme: darkMode,
        home: BlocConsumer<AuthCubit, AuthState>(
          builder: (context, state) {
            // unauthenticated => auth page
            if (state is Unauthenticated) {
              return const AuthPage();
            }
            // authenticated => home page
            else if (state is Authenticated) {
              return HomePage();
            }
            // loading
            else if (state is AuthLoading) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator.adaptive()),
              );
            } else {
              // Show a loading indicator for initial or any unexpected state
              return Scaffold(
                body: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
          },
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('User is not found')));
            }
          },
        ),
      ),
    );
  }
}
