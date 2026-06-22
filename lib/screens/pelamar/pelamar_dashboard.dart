import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

class PelamarDashboard extends StatefulWidget {
  const PelamarDashboard({super.key});
  @override
  State<PelamarDashboard> createState() => _PelamarDashboardState();
}

class _PelamarDashboardState extends State<PelamarDashboard> {
  int _selectedIndex = 0;
  Map<String, dynamic> _user = {};
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadStats();
  }

  Future<void> _loadUser() async {
    _user = await AuthService.getUser();
    if (mounted) setState(() {});
  }

  Future<void> _loadStats() async {
    try {
      final res = await ApiService.get('/pelamar/dashboard');
      setState(() => _stats = res['data'] ?? {});
    } catch (_) {}
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Yakin ingin keluar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (ok == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.login, (_) => false);
      }
    }
  }

  Widget _buildHome() => RefreshIndicator(
        onRefresh: () async {
          await _loadStats();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Text(
                        (_user['nama'] as String? ?? 'U')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Selamat Datang,',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          Text(_user['nama'] ?? '',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Stats
              const Text('Status Lamaran',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                      label: 'Total Lamaran',
                      value: '${_stats['total_lamaran'] ?? 0}',
                      icon: Icons.send_outlined,
                      color: AppTheme.primary),
                  StatCard(
                      label: 'Menunggu',
                      value: '${_stats['menunggu'] ?? 0}',
                      icon: Icons.hourglass_empty_outlined,
                      color: AppTheme.warning),
                  StatCard(
                      label: 'Interview',
                      value: '${_stats['interview'] ?? 0}',
                      icon: Icons.people_outline,
                      color: AppTheme.accent),
                  StatCard(
                      label: 'Diterima',
                      value: '${_stats['diterima'] ?? 0}',
                      icon: Icons.check_circle_outline,
                      color: AppTheme.success),
                ],
              ),
              const SizedBox(height: 20),
              // Quick actions
              const Text('Menu Cepat',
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
                  _QuickActionCard(
                    icon: Icons.work_outline,
                    label: 'Lowongan',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.lowonganList),
                  ),
                  _QuickActionCard(
                    icon: Icons.description_outlined,
                    label: 'Lamaran Saya',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.lamaranList),
                  ),
                  _QuickActionCard(
                    icon: Icons.folder_outlined,
                    label: 'Berkas',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.berkasList),
                  ),
                  _QuickActionCard(
                    icon: Icons.people_outline,
                    label: 'Interview',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.interviewList),
                  ),
                  _QuickActionCard(
                    icon: Icons.school_outlined,
                    label: 'Training',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.trainingList),
                  ),
                  _QuickActionCard(
                    icon: Icons.notifications_outlined,
                    label: 'Notifikasi',
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.notifikasi),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      // Lowongan tab
      Builder(
        builder: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_selectedIndex == 1) {
              Navigator.pushNamed(context, AppRoutes.lowonganList);
            }
          });
          return const SizedBox();
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('BBW Recruitment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifikasi),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.profil),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _buildHome(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) {
          setState(() => _selectedIndex = i);
          switch (i) {
            case 1:
              Navigator.pushNamed(context, AppRoutes.lowonganList);
              break;
            case 2:
              Navigator.pushNamed(context, AppRoutes.lamaranList);
              break;
            case 3:
              Navigator.pushNamed(context, AppRoutes.trainingList);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Lowongan'),
          NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Lamaran'),
          NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school),
              label: 'Training'),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickActionCard(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.primary, size: 28),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
            ],
          ),
        ),
      );
}
