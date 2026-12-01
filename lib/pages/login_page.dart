import 'dashboard_page.dart';
import 'spv_dashboard_page.dart';
import 'user_dashboard_page.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool showPassword = false;
  bool isLoading = false;

  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);
  static const Color greyColor = Color(0xFF84939B);

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // =====================================================
  // LOGIN KE BACKEND API
  // =====================================================


Future<void> handleLogin() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() {
    isLoading = true;
  });

  try {
    final result = await AuthService.login(
      username: usernameController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted) return;

    final user = Map<String, dynamic>.from(result['user'] as Map);

    final roles = List<String>.from(
      user['roles'] ?? [],
    );

    if (roles.isEmpty) {
      throw Exception('Akun belum memiliki role yang sesuai.');
    }

    const supervisorRoles = [
      'SUPERADMIN',
      'SPV_HRD',
      'SPV_GA',
    ];

    final supervisorRole = roles.firstWhere(
      (role) => supervisorRoles.contains(role),
      orElse: () => '',
    );

    if (supervisorRole.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SpvDashboardPage(
            user: user,
            role: supervisorRole,
          ),
        ),
      );
      return;
    }

    final operationalRole = roles.firstWhere(
      (role) => role == 'OB' || role == 'DRIVER',
      orElse: () => '',
    );

    if (operationalRole.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardPage(
            user: user,
            role: operationalRole,
          ),
        ),
      );
      return;
    }

    // Dashboard USER
if (roles.contains('USER')) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => UserDashboardPage(
        user: user,
      ),
    ),
  );
  return;
}

throw Exception(
  'Role akun belum didukung untuk aplikasi mobile.',
);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          e.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 30,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Column(
                children: [
                  // LOGO APLIKASI
                  Container(
                    width: 100,
                    height: 100,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/Patch 4.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.business,
                          size: 55,
                          color: primaryColor,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'OB & DRIVER MONITORING',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: darkColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'OB & DRIVER DAILY ACTIVITY MANAGEMENT SYSTEM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      color: greyColor,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // LOGIN CARD
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.035),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selamat Datang',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Silakan masuk menggunakan akun OB atau DRIVER Anda.',
                            style: TextStyle(
                              fontSize: 13,
                              color: greyColor,
                            ),
                          ),

                          const SizedBox(height: 30),

                          // USERNAME
                          const Text(
                            'Username',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: darkColor,
                            ),
                          ),

                          const SizedBox(height: 9),

                          TextFormField(
                            controller: usernameController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: !isLoading,
                            decoration: InputDecoration(
                              hintText: 'Masukkan username',
                              prefixIcon: const Icon(
                                Icons.person_outline,
                                color: greyColor,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5EAEC),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5EAEC),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: primaryColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Username wajib diisi';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 22),

                          // PASSWORD
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: darkColor,
                            ),
                          ),

                          const SizedBox(height: 9),

                          TextFormField(
                            controller: passwordController,
                            obscureText: !showPassword,
                            textInputAction: TextInputAction.done,
                            enabled: !isLoading,
                            onFieldSubmitted: (_) => handleLogin(),
                            decoration: InputDecoration(
                              hintText: 'Masukkan password',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: greyColor,
                              ),
                              suffixIcon: IconButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        setState(() {
                                          showPassword =
                                              !showPassword;
                                        });
                                      },
                                icon: Icon(
                                  showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: greyColor,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5EAEC),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5EAEC),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: primaryColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password wajib diisi';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // TOMBOL LOGIN
                          SizedBox(
                            width: double.infinity,
                            height: 53,
                            child: ElevatedButton(
                              onPressed:
                                  isLoading ? null : handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    primaryColor.withOpacity(0.6),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 23,
                                      height: 23,
                                      child:
                                          CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'MASUK',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'OB & DRIVER Monitoring System',
                    style: TextStyle(
                      fontSize: 12,
                      color: greyColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    '© 2026 All Rights Reserved',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFFADB7BB),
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
