import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import '../client.dart';
import '../services/report_access.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  final void Function(BuildContext) onLogin;

  const LoginScreen({
    super.key,
    required this.onLogin,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;
  String selectedRole = 'citizen';

  bool get isAdmin => selectedRole == 'admin';

  static const green = Color(0xFF246B50);
  static const darkGreen = Color(0xFF174B38);
  static const background = Color(0xFFF0F6F2);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget roleCard({
    required String role,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = selectedRole == role;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isLoading ? null : () => setState(() => selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? green.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? green : Colors.black12,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? darkGreen : Colors.grey),
              const SizedBox(height: 7),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: selected ? darkGreen : Colors.black54,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> clearExistingSession() async {
    if (client.auth.authInfo != null) {
      final signedOut = await client.auth.signOutDevice();

      if (!signedOut) {
        throw StateError('Unable to clear the previous session.');
      }

      currentRole = 'citizen';
    }
  }

  Future<void> demoLogin(String role) async {
    if (!mounted || isLoading) return;

    setState(() => isLoading = true);

    try {
      await clearExistingSession();
      final authSuccess = await client.account.demoLogin(role);

      if (authSuccess == null) {
        showMessage(
          role == 'admin'
              ? 'Authority demo access is currently disabled. Please sign in with your administrator credentials.'
              : 'Citizen demo access is currently unavailable. Please try again later.',
        );
        return;
      }

      await client.auth.updateSignedInUser(authSuccess);
      await loadCurrentRole();

      if (!mounted) return;

      if (currentRole != role) {
        await client.auth.signOutDevice();
        currentRole = 'citizen';
        showMessage('Demo role verification failed.');
        return;
      }

      widget.onLogin(context);
    } catch (e) {
      showMessage('Tester error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> loginUser() async {
    if (!mounted || isLoading) return;

    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password.'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await clearExistingSession();
      final authSuccess = await client.account.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      if (authSuccess != null) {
        await client.auth.updateSignedInUser(authSuccess);
        await loadCurrentRole();

        if (!mounted) return;

        if (currentRole != selectedRole) {
          await client.auth.signOutDevice();
          currentRole = 'citizen';

          showMessage(
            isAdmin
                ? 'This account does not have authority access.'
                : 'This account is not a citizen account.',
          );
          return;
        }

        widget.onLogin(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid email or password.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE3F1E8),
              Color(0xFFF7FAF8),
              Color(0xFFEAF4ED),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    decoration: BoxDecoration(
                      color: green,
                      borderRadius: BorderRadius.circular(23),
                      boxShadow: [
                        BoxShadow(
                          color: green.withValues(alpha: 0.22),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_city_rounded,
                      color: Colors.white,
                      size: 39,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'CivicLens Lite',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Making our communities better, together.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Card(
                    color: Colors.white,
                    elevation: 5,
                    shadowColor: green.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Welcome Back!',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Sign in to stay connected with your community.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              roleCard(
                                role: 'citizen',
                                title: 'Citizen',
                                subtitle: 'Report & track',
                                icon: Icons.people_outline,
                              ),
                              const SizedBox(width: 12),
                              roleCard(
                                role: 'admin',
                                title: 'Authority',
                                subtitle: 'Manage & resolve',
                                icon: Icons.admin_panel_settings_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Email Address',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 9),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'Enter your email',
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                color: green,
                              ),
                              filled: true,
                              fillColor: background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 9),
                          TextField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: green,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    obscurePassword = !obscurePassword;
                                  });
                                },
                              ),
                              filled: true,
                              fillColor: background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Normal login button
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : loginUser,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      isAdmin
                                          ? 'Sign In as Admin'
                                          : 'Sign In as Citizen',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          const SizedBox(height: 22),

                          const SizedBox(height: 18),
                          const Divider(),
                          const SizedBox(height: 10),
                          const Text(
                            'QUICK DEMO ACCESS',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => demoLogin('citizen'),
                            icon: const Icon(Icons.people_outline),
                            label: const Text(
                              'Login as Tester — Citizen',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: green,
                              padding: const EdgeInsets.all(14),
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => demoLogin('admin'),
                            icon: const Icon(
                              Icons.admin_panel_settings_outlined,
                            ),
                            label: const Text(
                              'Login as Tester — Admin',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: darkGreen,
                              padding: const EdgeInsets.all(14),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (!isAdmin)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Flexible(
                                  child: Text(
                                    "Don't have an account?",
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegistrationScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      color: green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Building better communities, one report at a time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
