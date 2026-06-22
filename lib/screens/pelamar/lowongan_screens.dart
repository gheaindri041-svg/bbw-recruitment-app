import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

class LowonganListScreen extends StatefulWidget {
  final bool isAdmin;
  const LowonganListScreen({super.key, this.isAdmin = false});
  @override
  State<LowonganListScreen> createState() => _LowonganListScreenState();
}

class _LowonganListScreenState extends State<LowonganListScreen> {
  List _data = [];
  bool _loading = true;
  String _error = '';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/lowongan');
      setState(() {
        _data = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List get _filtered => _data
      .where((e) => (e['judul'] as String? ?? '')
          .toLowerCase()
          .contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lowongan Pekerjaan'),
        actions: widget.isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => Navigator.pushNamed(
                      context, AppRoutes.lowonganForm),
                )
              ]
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Cari lowongan...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingWidget()
                : _error.isNotEmpty
                    ? Center(
                        child: Text(_error,
                            style:
                                const TextStyle(color: AppTheme.danger)))
                    : _filtered.isEmpty
                        ? const EmptyWidget(
                            message: 'Belum ada lowongan tersedia',
                            icon: Icons.work_off_outlined)
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              itemCount: _filtered.length,
                              itemBuilder: (ctx, i) =>
                                  _LowonganCard(item: _filtered[i]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _LowonganCard extends StatelessWidget {
  final Map item;
  const _LowonganCard({required this.item});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.lowonganDetail,
            arguments: item,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item['judul'] ?? '-',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark)),
                    ),
                    StatusBadge(status: item['status'] ?? 'aktif'),
                  ],
                ),
                const SizedBox(height: 6),
                if (item['departemen'] != null)
                  Row(children: [
                    const Icon(Icons.business_outlined,
                        size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(item['departemen'],
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textMuted)),
                  ]),
                const SizedBox(height: 4),
                if (item['lokasi'] != null)
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(item['lokasi'],
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textMuted)),
                  ]),
                const SizedBox(height: 8),
                if (item['deadline'] != null)
                  Row(children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: AppTheme.warning),
                    const SizedBox(width: 4),
                    Text('Deadline: ${item['deadline']}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.warning)),
                  ]),
              ],
            ),
          ),
        ),
      );
}

class LowonganDetailScreen extends StatefulWidget {
  const LowonganDetailScreen({super.key});
  @override
  State<LowonganDetailScreen> createState() => _LowonganDetailScreenState();
}

class _LowonganDetailScreenState extends State<LowonganDetailScreen> {
  bool _applying = false;

  Future<void> _apply(Map item) async {
    setState(() => _applying = true);
    try {
      final res = await ApiService.post('/lamaran/apply', {
        'lowongan_id': item['id'],
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['message'] ?? 'Lamaran terkirim!'),
          backgroundColor: AppTheme.success));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString()), backgroundColor: AppTheme.danger));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as Map;
    return Scaffold(
      appBar: AppBar(title: Text(item['judul'] ?? 'Detail Lowongan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(item['judul'] ?? '',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textDark)),
                        ),
                        StatusBadge(status: item['status'] ?? 'aktif'),
                      ],
                    ),
                    const Divider(height: 24),
                    InfoRow(
                        icon: Icons.business_outlined,
                        label: 'Departemen',
                        value: item['departemen'] ?? '-'),
                    InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Lokasi',
                        value: item['lokasi'] ?? '-'),
                    InfoRow(
                        icon: Icons.work_outline,
                        label: 'Tipe',
                        value: item['tipe_pekerjaan'] ?? '-'),
                    InfoRow(
                        icon: Icons.payments_outlined,
                        label: 'Gaji',
                        value: item['gaji'] ?? 'Negotiable'),
                    InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Deadline',
                        value: item['deadline'] ?? '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (item['deskripsi'] != null) ...[
              const Text('Deskripsi Pekerjaan',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(item['deskripsi'] ?? '',
                      style: const TextStyle(
                          height: 1.6, color: AppTheme.textMuted)),
                ),
              ),
            ],
            if (item['persyaratan'] != null) ...[
              const SizedBox(height: 12),
              const Text('Persyaratan',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(item['persyaratan'] ?? '',
                      style: const TextStyle(
                          height: 1.6, color: AppTheme.textMuted)),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _applying ? null : () => _apply(item),
                icon: _applying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send_outlined),
                label: Text(_applying ? 'Mengirim...' : 'Lamar Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
