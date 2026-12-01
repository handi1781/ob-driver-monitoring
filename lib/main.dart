
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/notification_service.dart';
import 'services/auth_service.dart';

import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/spv_dashboard_page.dart';
import 'pages/user_dashboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await NotificationService.initialize();

  runApp(const OBMonitoringApp());
}

class OBMonitoringApp extends StatelessWidget {
  const OBMonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OB Driver Monitoring',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF08745C),
        ),
      ),
      home: const SessionChecker(),
    );
  }
}

class SessionChecker extends StatefulWidget {
  const SessionChecker({super.key});

  @override
  State<SessionChecker> createState() => _SessionCheckerState();
}

class _SessionCheckerState extends State<SessionChecker> {
  late Future<Map<String, dynamic>?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = AuthService.checkSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final session = snapshot.data;

        if (session == null) {
          return const LoginPage();
        }

        final user = Map<String, dynamic>.from(
          session['user'] as Map,
        );

        final roles = List<String>.from(
          user['roles'] ?? [],
        );

        if (roles.isEmpty) {
          return const LoginPage();
        }

        // Prioritaskan role pengawas.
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
          return SpvDashboardPage(
            user: user,
            role: supervisorRole,
          );
        }

        // Dashboard khusus USER.
        if (roles.contains('USER')) {
          return UserDashboardPage(
            user: user,
          );
        }

        // Dashboard OB dan DRIVER.
        final operationalRole = roles.firstWhere(
          (role) => role == 'OB' || role == 'DRIVER',
          orElse: () => '',
        );

        if (operationalRole.isNotEmpty) {
          return DashboardPage(
            user: user,
            role: operationalRole,
          );
        }

        // HRD dan GA belum mendapatkan dashboard mobile.
        return const LoginPage();
      },
    );
  }
}
