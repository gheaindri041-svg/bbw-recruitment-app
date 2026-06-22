import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

// ─── HRD DASHBOARD ───────────────────────────────────────────────────────────

class HrdDashboard extends StatefulWidget {
  const HrdDashboard({super.key});
  @override
  State<HrdDashboard> createState() => _HrdDashboardState();
}

class _HrdDashboardState extends State<HrdDashboard> {
  Map<String, dynamic> _stats = {};
  Map<String, dynamic> _user = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _user = await AuthService.getUser();
    try {
      final res = await ApiService.get('/hrd/dashboard');
      setState(() {
        _stats = res['data'] ?? {};
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard HRD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (_) => false);
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreeting(),
                    const SizedBox(height: 20),
                    const Text('Ringkasan',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.5,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                            label: 'Lowongan Aktif',
                            value: '${_stats['lowongan_aktif'] ?? 0}',
                            icon: Icons.work_outline,
                            color: AppTheme.primary),
                        StatCard(
                            label: 'Lamaran Baru',
                            value: '${_stats['lamaran_baru'] ?? 0}',
                            icon: Icons.inbox_outlined,
                            color: AppTheme.accent),
                        StatCard(
                            label: 'Jadwal Interview',
                            value: '${_stats['jadwal_interview'] ?? 0}',
                            icon: Icons.calendar_today_outlined,
                            color: AppTheme.warning),
                        StatCard(
                            label: 'Kandidat Lulus',
                            value: '${_stats['kandidat_lulus'] ?? 0}',
                            icon: Icons.check_circle_outline,
                            color: AppTheme.success),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Menu HRD',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    _buildMenuGrid(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGreeting() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.badge_outlined, color: Colors.white, size: 36),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dashboard HRD',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                Text(_user['nama'] ?? '',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      );

  Widget _buildMenuGrid(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _HrdMenu(
              icon: Icons.work_outline,
              label: 'Kelola\nLowongan',
              color: AppTheme.primary,
              route: AppRoutes.lowonganList),
          _HrdMenu(
              icon: Icons.description_outlined,
              label: 'Review\nLamaran',
              color: AppTheme.accent,
              route: AppRoutes.lamaranList),
          _HrdMenu(
              icon: Icons.folder_outlined,
              label: 'Verifikasi\nBerkas',
              color: AppTheme.warning,
              route: AppRoutes.berkasList),
          _HrdMenu(
              icon: Icons.people_outline,
              label: 'Jadwal\nInterview',
              color: AppTheme.success,
              route: AppRoutes.interviewList),
          _HrdMenu(
              icon: Icons.notifications_outlined,
              label: 'Notifikasi',
              color: AppTheme.danger,
              route: AppRoutes.notifikasi),
          _HrdMenu(
              icon: Icons.person_outline,
              label: 'Profil',
              color: AppTheme.textMuted,
              route: AppRoutes.profil),
        ],
      );
}

class _HrdMenu extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  const _HrdMenu(
      {required this.icon,
      required this.label,
      required this.color,
      required this.route});

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(context, route),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
            ],
          ),
        ),
      );
}

// ─── TRAINER DASHBOARD ────────────────────────────────────────────────────────

class TrainerDashboard extends StatefulWidget {
  const TrainerDashboard({super.key});
  @override
  State<TrainerDashboard> createState() => _TrainerDashboardState();
}

class _TrainerDashboardState extends State<TrainerDashboard> {
  Map<String, dynamic> _stats = {};
  Map<String, dynamic> _user = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _user = await AuthService.getUser();
    try {
      final res = await ApiService.get('/trainer/dashboard');
      setState(() {
        _stats = res['data'] ?? {};
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Trainer'),
        backgroundColor: const Color(0xFF0891B2),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.login, (_) => false);
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [
                              Color(0xFF0891B2),
                              Color(0xFF0E7490)
                            ]),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.school,
                              color: Colors.white, size: 36),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Dashboard Trainer',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                              Text(_user['nama'] ?? '',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.5,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                            label: 'Program Training',
                            value: '${_stats['total_training'] ?? 0}',
                            icon: Icons.school_outlined,
                            color: const Color(0xFF0891B2)),
                        StatCard(
                            label: 'Total Materi',
                            value: '${_stats['total_materi'] ?? 0}',
                            icon: Icons.article_outlined,
                            color: AppTheme.primary),
                        StatCard(
                            label: 'Peserta Aktif',
                            value: '${_stats['peserta_aktif'] ?? 0}',
                            icon: Icons.people_outline,
                            color: AppTheme.success),
                        StatCard(
                            label: 'Selesai',
                            value: '${_stats['peserta_selesai'] ?? 0}',
                            icon: Icons.check_circle_outline,
                            color: AppTheme.warning),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Menu Trainer',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _HrdMenu(
                            icon: Icons.school_outlined,
                            label: 'Program\nTraining',
                            color: const Color(0xFF0891B2),
                            route: AppRoutes.trainingList),
                        _HrdMenu(
                            icon: Icons.people_outline,
                            label: 'Peserta\nTraining',
                            color: AppTheme.primary,
                            route: '/trainer/peserta'),
                        _HrdMenu(
                            icon: Icons.notifications_outlined,
                            label: 'Notifikasi',
                            color: AppTheme.danger,
                            route: AppRoutes.notifikasi),
                        _HrdMenu(
                            icon: Icons.person_outline,
                            label: 'Profil',
                            color: AppTheme.textMuted,
                            route: AppRoutes.profil),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
