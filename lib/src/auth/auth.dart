import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '/src/home/home.dart';

class AuthRouter extends StatefulWidget {
  const AuthRouter({super.key});

  @override
  State<AuthRouter> createState() => _AuthRouterState();
}

class _AuthRouterState extends State<AuthRouter> {
  final _auth = LocalAuthentication();
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricsAndAuthenticate();
    });
  }

  Future<void> _checkBiometricsAndAuthenticate() async {
    bool authenticated = false;

    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final canCheck = await _auth.canCheckBiometrics;
        if (canCheck) {
          authenticated = await _auth.authenticate(
            localizedReason: 'Authenticate to continue',
            options: const AuthenticationOptions(
              biometricOnly: true,
              stickyAuth: true,
            ),
          );
        }
      } else if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
        authenticated = await _showModernPasswordPrompt();
      } else {
        authenticated = true;
      }
    } catch (e) {
      if (kDebugMode) print('Auth error: $e');
    }

    if (!mounted) return;

    setState(() {
      _isAuthenticated = authenticated;
    });

    if (_isAuthenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  }

  Future<bool> _showModernPasswordPrompt() async {
    String? password;
    final controller = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 360,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'System Authentication',
                    style: TextStyle(
                      color: Colors.grey[100],
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Enter your password to continue',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: controller,
                    obscureText: true,
                    autofocus: true,
                    style: TextStyle(color: Colors.grey[100]),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF2C2C2C),
                      hintText: 'Password',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey[700]!),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4C91FF), Color(0xFF1E60FF)],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Submit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    password = controller.text.trim();
    if (password.isEmpty) return false;

    // Linux PAM check
    if (Platform.isLinux) {
      try {
        final process = await Process.start('sudo', [
          '-kS',
          'true',
        ], runInShell: true);
        process.stdin.write('$password\n');
        await process.stdin.flush();
        await process.stdin.close();
        final exitCode = await process.exitCode;
        return exitCode == 0;
      } catch (e) {
        if (kDebugMode) print('PAM check failed: $e');
        return false;
      }
    }

    return password.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: const Color(0xFF4C91FF),
                strokeWidth: 3.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Authenticating...',
              style: TextStyle(color: Colors.grey[300], fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
