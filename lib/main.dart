import 'package:flutter/material.dart';
import 'utils/app_theme.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/hrd_trainer_dashboard.dart';
import 'screens/pelamar/pelamar_dashboard.dart';
import 'screens/pelamar/lowongan_screens.dart';
import 'screens/pelamar/training_screens.dart';
import 'screens/pelamar/other_screens.dart';

void main() {
  runApp(const BBWRecruitmentApp());
}

class BBWRecruitmentApp extends StatelessWidget {
  const BBWRecruitmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BBW Recruitment',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),

        // Dashboards
        AppRoutes.adminDashboard: (_) => const AdminDashboard(),
        AppRoutes.hrdDashboard: (_) => const HrdDashboard(),
        AppRoutes.trainerDashboard: (_) => const TrainerDashboard(),
        AppRoutes.pelamarDashboard: (_) => const PelamarDashboard(),

        // Lowongan
        AppRoutes.lowonganList: (_) => const LowonganListScreen(),
        AppRoutes.lowonganDetail: (_) => const LowonganDetailScreen(),

        // Lamaran
        AppRoutes.lamaranList: (_) => const LamaranListScreen(),
        AppRoutes.lamaranDetail: (_) => const LamaranDetailScreen(),

        // Interview
        AppRoutes.interviewList: (_) => const InterviewListScreen(),

        // Training
        AppRoutes.trainingList: (_) => const TrainingListScreen(),
        AppRoutes.trainingDetail: (_) => const TrainingDetailScreen(),

        // Berkas
        AppRoutes.berkasList: (_) => const BerkasListScreen(),

        // Profil & Notifikasi
        AppRoutes.profil: (_) => const ProfilScreen(),
        AppRoutes.notifikasi: (_) => const NotifikasiScreen(),
      },
    );
  }
}
