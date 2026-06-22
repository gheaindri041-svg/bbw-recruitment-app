import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

// ─── LAMARAN LIST ─────────────────────────────────────────────────────────────

class LamaranListScreen extends StatefulWidget {
  const LamaranListScreen({super.key});
  @override
  State<LamaranListScreen> createState() => _LamaranListScreenState();
}

class _LamaranListScreenState extends State<LamaranListScreen> {
  List _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/lamaran');
      setState(() {
        _data = res['data'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Lamaran')),
      body: _loading
          ? const LoadingWidget()
          : _data.isEmpty
              ? const EmptyWidget(
                  message: 'Belum ada lamaran',
                  icon: Icons.description_outlined)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _data.length,
                    itemBuilder: (ctx, i) {
                      final item = _data[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: const CircleAvatar(
                            backgroundColor: AppTheme.primary,
                            child: Icon(Icons.description,
                                color: Colors.white, size: 20),
                          ),
                          title: Text(
                              item['judul_lowongan'] ??
                                  item['nama'] ??
                                  '-',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item['tanggal_lamar'] != null)
                                Text(
                                    'Dilamar: ${item['tanggal_lamar']}',
                                    style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                          trailing: StatusBadge(
                              status: item['status'] ?? 'pending'),
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.lamaranDetail,
                              arguments: item),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// ─── INTERVIEW LIST ───────────────────────────────────────────────────────────

class InterviewListScreen extends StatefulWidget {
  const InterviewListScreen({super.key});
  @override
  State<InterviewListScreen> createState() => _InterviewListScreenState();
}

class _InterviewListScreenState extends State<InterviewListScreen> {
  List _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/interview');
      setState(() {
        _data = res['data'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Interview')),
      body: _loading
          ? const LoadingWidget()
          : _data.isEmpty
              ? const EmptyWidget(
                  message: 'Belum ada jadwal interview',
                  icon: Icons.people_outline)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _data.length,
                    itemBuilder: (ctx, i) {
                      final item = _data[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                        item['nama_pelamar'] ??
                                            item['judul_lowongan'] ??
                                            '-',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15)),
                                  ),
                                  StatusBadge(
                                      status: item['status'] ?? 'pending'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              InfoRow(
                                  icon: Icons.calendar_today_outlined,
                                  label: 'Tanggal',
                                  value: item['tanggal'] ?? '-'),
                              InfoRow(
                                  icon: Icons.access_time_outlined,
                                  label: 'Jam',
                                  value: item['jam'] ?? '-'),
                              InfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: 'Lokasi',
                                  value: item['lokasi'] ?? '-'),
                              if (item['nilai_akhir'] != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                      color: AppTheme.success
                                          .withOpacity(0.1),
                                      borderRadius:
                                          BorderRadius.circular(8)),
                                  child: Text(
                                    'Nilai: ${item['nilai_akhir']}',
                                    style: const TextStyle(
                                        color: AppTheme.success,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// ─── BERKAS (DOCUMENTS) ───────────────────────────────────────────────────────

class BerkasListScreen extends StatefulWidget {
  const BerkasListScreen({super.key});
  @override
  State<BerkasListScreen> createState() => _BerkasListScreenState();
}

class _BerkasListScreenState extends State<BerkasListScreen> {
  List _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/berkas');
      setState(() {
        _data = res['data'] ?? [];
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
        title: const Text('Berkas Dokumen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () {
              // Upload new file
            },
          )
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : _data.isEmpty
              ? const EmptyWidget(
                  message: 'Belum ada berkas terupload',
                  icon: Icons.folder_outlined)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _data.length,
                    itemBuilder: (ctx, i) {
                      final item = _data[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.file_present_outlined,
                                color: AppTheme.accent),
                          ),
                          title: Text(item['jenis_berkas'] ?? '-',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(
                              item['nama_file'] ??
                                  item['file_path'] ??
                                  '-',
                              style: const TextStyle(fontSize: 12)),
                          trailing: StatusBadge(
                              status:
                                  item['status_verifikasi'] ?? 'pending'),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// ─── NOTIFIKASI ───────────────────────────────────────────────────────────────

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});
  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  List _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/notifikasi');
      setState(() {
        _data = res['data'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: _loading
          ? const LoadingWidget()
          : _data.isEmpty
              ? const EmptyWidget(
                  message: 'Tidak ada notifikasi', icon: Icons.notifications_none)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _data.length,
                    itemBuilder: (ctx, i) {
                      final item = _data[i];
                      final bool isRead =
                          item['is_read'] == true || item['is_read'] == 1;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: isRead ? null : AppTheme.primary.withOpacity(0.04),
                        child: ListTile(
                          leading: Icon(
                            Icons.notifications,
                            color: isRead
                                ? AppTheme.textMuted
                                : AppTheme.primary,
                          ),
                          title: Text(item['judul'] ?? '-',
                              style: TextStyle(
                                  fontWeight: isRead
                                      ? FontWeight.normal
                                      : FontWeight.w700)),
                          subtitle: Text(item['pesan'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12)),
                          trailing: !isRead
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primary,
                                    shape: BoxShape.circle,
                                  ))
                              : null,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

// ─── PROFIL ───────────────────────────────────────────────────────────────────

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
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
      final res = await ApiService.get('/profil');
      setState(() {
        _user = {..._user, ...(res['data'] ?? {})};
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: _loading
          ? const LoadingWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: AppTheme.primary,
                          child: Text(
                            (_user['nama'] as String? ?? 'U')
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(_user['nama'] ?? '',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _user['role']?.toString().toUpperCase() ?? '',
                            style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Informasi Akun',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          const Divider(height: 20),
                          InfoRow(
                              icon: Icons.person_outline,
                              label: 'Nama Lengkap',
                              value: _user['nama'] ?? '-'),
                          InfoRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: _user['email'] ?? '-'),
                          if (_user['telepon'] != null)
                            InfoRow(
                                icon: Icons.phone_outlined,
                                label: 'Telepon',
                                value: _user['telepon']),
                          if (_user['alamat'] != null)
                            InfoRow(
                                icon: Icons.location_on_outlined,
                                label: 'Alamat',
                                value: _user['alamat']),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await AuthService.logout();
                        if (mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                              context, AppRoutes.login, (_) => false);
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.danger),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─── LAMARAN DETAIL ───────────────────────────────────────────────────────────

class LamaranDetailScreen extends StatelessWidget {
  const LamaranDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as Map;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Lamaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                          item['judul_lowongan'] ?? item['nama'] ?? '-',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                    StatusBadge(status: item['status'] ?? 'pending'),
                  ],
                ),
                const Divider(height: 24),
                InfoRow(
                    icon: Icons.person_outline,
                    label: 'Nama Pelamar',
                    value: item['nama_pelamar'] ?? '-'),
                InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Tanggal Lamar',
                    value: item['tanggal_lamar'] ?? '-'),
                InfoRow(
                    icon: Icons.info_outline,
                    label: 'Status',
                    value: item['status'] ?? '-'),
                if (item['catatan'] != null) ...[
                  const SizedBox(height: 10),
                  const Text('Catatan',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(item['catatan'],
                      style: const TextStyle(
                          color: AppTheme.textMuted, height: 1.5)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
