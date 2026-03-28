import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/swipe_screen.dart';
import 'providers/repo_provider.dart';

void main() {
  runApp(const RepoSwipeApp());
}

class RepoSwipeApp extends StatefulWidget {
  const RepoSwipeApp({super.key});

  @override
  State<RepoSwipeApp> createState() => _RepoSwipeAppState();
}

class _RepoSwipeAppState extends State<RepoSwipeApp> {
  // Simulated Auth State
  bool _isLoggedIn = false;

  void _toggleAuth() {
    setState(() {
      _isLoggedIn = !_isLoggedIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RepoProvider()),
      ],
      child: MaterialApp(
        title: 'RepoSwipe',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0F0F0F),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blueAccent,
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        ),
        home: Consumer<RepoProvider>(
          builder: (context, provider, child) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _isLoggedIn 
                ? SwipeScreen(
                    onLogout: _toggleAuth, 
                    key: const ValueKey('swipe'),
                  )
                : LoginScreen(
                    onLogin: _toggleAuth, 
                    key: const ValueKey('login'),
                  ),
            );
          },
        ),
      ),
    );
  }
}
