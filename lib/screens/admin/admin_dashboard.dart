import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic> _stats = {};
  bool _loading = true;
  int _selectedIndex = 0;
  Map<String, dynamic> _user = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _user = await AuthService.getUser();
    try {
      final res = await ApiService.get('/admin/dashboard');
      setState(() {
        _stats = res['data'] ?? {};
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
          context, AppRoutes.login, (_) => false);
    }
  }

  Widget _buildHome() => _loading
      ? const LoadingWidget()
      : RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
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
                      const Icon(Icons.admin_panel_settings,
                          color: Colors.white, size: 36),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Dashboard Admin',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          Text(_user['nama'] ?? 'Admin',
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
                // Stats grid
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StatCard(
                        label: 'Total Pengguna',
                        value: '${_stats['total_pengguna'] ?? 0}',
                        icon: Icons.people_outline,
                        color: AppTheme.primary),
                    StatCard(
                        label: 'Lowongan Aktif',
                        value: '${_stats['lowongan_aktif'] ?? 0}',
                        icon: Icons.work_outline,
                        color: AppTheme.success),
                    StatCard(
                        label: 'Total Lamaran',
                        value: '${_stats['total_lamaran'] ?? 0}',
                        icon: Icons.description_outlined,
                        color: AppTheme.accent),
                    StatCard(
                        label: 'Interview',
                        value: '${_stats['total_interview'] ?? 0}',
                        icon: Icons.people_outline,
                        color: AppTheme.warning),
                    StatCard(
                        label: 'Program Training',
                        value: '${_stats['total_training'] ?? 0}',
                        icon: Icons.school_outlined,
                        color: Color(0xFF7C3AED)),
                    StatCard(
                        label: 'Peserta Training',
                        value: '${_stats['total_peserta'] ?? 0}',
                        icon: Icons.person_outline,
                        color: Color(0xFF0891B2)),
                  ],
                ),
                const SizedBox(height: 20),
                // Chart placeholder
                if (_stats['chart_lamaran'] != null) ...[
                  const Text('Lamaran per Bulan',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            barGroups: List.generate(
                              (_stats['chart_lamaran'] as List).length,
                              (i) {
                                final item = (_stats['chart_lamaran'] as List)[i];
                                return BarChartGroupData(x: i, barRods: [
                                  BarChartRodData(
                                    toY: (item['total'] as num?)
                                            ?.toDouble() ??
                                        0,
                                    color: AppTheme.primary,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ]);
                              },
                            ),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, _) {
                                    final months = (_stats['chart_lamaran']
                                            as List);
                                    final i = v.toInt();
                                    if (i < 0 || i >= months.length)
                                      return const SizedBox();
                                    return Text(
                                      months[i]['bulan']?.toString() ?? '',
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                // Admin menu
                const Text('Manajemen',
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
                    _AdminMenuCard(
                        icon: Icons.work_outline,
                        label: 'Lowongan',
                        color: AppTheme.primary,
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.lowonganList,
                            arguments: {'isAdmin': true})),
                    _AdminMenuCard(
                        icon: Icons.description_outlined,
                        label: 'Lamaran',
                        color: AppTheme.accent,
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.lamaranList)),
                    _AdminMenuCard(
                        icon: Icons.people_outline,
                        label: 'Interview',
                        color: AppTheme.warning,
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.interviewList)),
                    _AdminMenuCard(
                        icon: Icons.school_outlined,
                        label: 'Training',
                        color: const Color(0xFF7C3AED),
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.trainingList)),
                    _AdminMenuCard(
                        icon: Icons.manage_accounts_outlined,
                        label: 'Pengguna',
                        color: AppTheme.success,
                        onTap: () => Navigator.pushNamed(
                            context, '/admin/pengguna')),
                    _AdminMenuCard(
                        icon: Icons.notifications_outlined,
                        label: 'Notifikasi',
                        color: AppTheme.danger,
                        onTap: () => Navigator.pushNamed(
                            context, AppRoutes.notifikasi)),
                  ],
                ),
              ],
            ),
          ),
        );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BBW Recruitment — Admin'),
        actions: [
          IconButton(
              icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _buildHome(),
    );
  }
}

class _AdminMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _AdminMenuCard(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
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
