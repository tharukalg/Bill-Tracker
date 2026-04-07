import 'dart:async';
import 'package:bill_tracker/pages/Admin/views/admin_page.dart';
import 'package:bill_tracker/pages/Auth/blocs/auth_bloc.dart';
import 'package:bill_tracker/pages/Auth/views/auth.dart';
import 'package:bill_tracker/pages/BillSave/views/bill_tracker_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  // State variables to track progress
  bool _isTimerDone = false;
  AuthState? _pendingState;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animation
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    // 2. Start the Timer (Minimum Display Time)
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTimerDone = true;
        });
        _attemptNavigation();
      }
    });

    context.read<AuthBloc>().add(CheckAuthStatusEvent());
  }

  void _attemptNavigation() {
    // Only navigate if BOTH the timer is done AND we have the auth state
    if (_isTimerDone && _pendingState != null) {
      if (_pendingState is AuthAuthenticated) {
        final user = (_pendingState as AuthAuthenticated).user;

        // --- SECURE ROLE CHECK ---
        // Safely access app_metadata. If 'role' is null, default to 'user'.
        final role = user.appMetadata['role'] ?? 'user';

        if (role == 'admin') {
          _navigate(const AdminPage());
        } else {
          _navigate(const BillTrackerPage());
        }
      } else if (_pendingState is AuthUnauthenticated) {
        _navigate(const AuthPage());
      }
    }
  }

  void _navigate(Widget page) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, a, __, c) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          return SlideTransition(
            position: a.drive(Tween(begin: begin, end: end).chain(CurveTween(curve: curve))),
            child: c,
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // When Auth Check finishes, save the state but DON'T navigate yet
        // unless the timer is also done.
        if (state is AuthAuthenticated || state is AuthUnauthenticated) {
          _pendingState = state;
          _attemptNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: Lottie.asset(
                    'assets/Sandy Loading.json',
                    fit: BoxFit.contain,
                    // Make sure it doesn't stop if loading takes longer than animation
                    repeat: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}