import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart' hide ErrorWidget;

class TrainingListScreen extends StatefulWidget {
  const TrainingListScreen({super.key});
  @override
  State<TrainingListScreen> createState() => _TrainingListScreenState();
}

class _TrainingListScreenState extends State<TrainingListScreen> {
  List _data = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/training');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Program Training')),
      body: _loading
          ? const LoadingWidget()
          : _error.isNotEmpty
              ? Center(
                  child: Text(_error,
                      style: const TextStyle(color: AppTheme.danger)))
              : _data.isEmpty
                  ? const EmptyWidget(
                      message: 'Belum ada program training',
                      icon: Icons.school_outlined)
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _data.length,
                        itemBuilder: (ctx, i) =>
                            _TrainingCard(item: _data[i]),
                      ),
                    ),
    );
  }
}

class _TrainingCard extends StatelessWidget {
  final Map item;
  const _TrainingCard({required this.item});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.trainingDetail,
            arguments: item,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: const Color(0xFF0891B2).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.school,
                          color: Color(0xFF0891B2), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item['nama_training'] ?? '-',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (item['deskripsi'] != null)
                  Text(
                    (item['deskripsi'] as String).length > 100
                        ? '${(item['deskripsi'] as String).substring(0, 100)}...'
                        : item['deskripsi'],
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 13, height: 1.5),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (item['tanggal_mulai'] != null) ...[
                      const Icon(Icons.calendar_today_outlined,
                          size: 13, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text(item['tanggal_mulai'],
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textMuted)),
                      const SizedBox(width: 12),
                    ],
                    if (item['total_materi'] != null) ...[
                      const Icon(Icons.article_outlined,
                          size: 13, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text('${item['total_materi']} Materi',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textMuted)),
                    ],
                  ],
                ),
                if (item['progres'] != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value:
                                (item['progres'] as num?)?.toDouble() ?? 0,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation(
                                AppTheme.success),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                          '${((item['progres'] as num?)?.toDouble() ?? 0) * 100 ~/ 1}%',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.success)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

class TrainingDetailScreen extends StatefulWidget {
  const TrainingDetailScreen({super.key});
  @override
  State<TrainingDetailScreen> createState() => _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends State<TrainingDetailScreen> {
  List _materi = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final item = ModalRoute.of(context)!.settings.arguments as Map;
    try {
      final res = await ApiService.get('/training/${item['id']}/materi');
      setState(() {
        _materi = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as Map;
    return Scaffold(
      appBar: AppBar(title: Text(item['nama_training'] ?? 'Detail Training')),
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
                    Text(item['nama_training'] ?? '',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const Divider(height: 20),
                    if (item['deskripsi'] != null)
                      Text(item['deskripsi'],
                          style: const TextStyle(
                              color: AppTheme.textMuted, height: 1.6)),
                    const SizedBox(height: 12),
                    InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal Mulai',
                        value: item['tanggal_mulai'] ?? '-'),
                    InfoRow(
                        icon: Icons.calendar_month_outlined,
                        label: 'Tanggal Selesai',
                        value: item['tanggal_selesai'] ?? '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Materi Training',
                style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _loading
                ? const LoadingWidget()
                : _materi.isEmpty
                    ? const EmptyWidget(
                        message: 'Belum ada materi',
                        icon: Icons.article_outlined)
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _materi.length,
                        itemBuilder: (ctx, i) {
                          final m = _materi[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.primary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text('${i + 1}',
                                      style: const TextStyle(
                                          color: AppTheme.primary,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ),
                              title: Text(m['judul'] ?? '-',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: m['tipe'] != null
                                  ? Text(m['tipe'],
                                      style: const TextStyle(fontSize: 12))
                                  : null,
                              trailing: m['selesai'] == true
                                  ? const Icon(Icons.check_circle,
                                      color: AppTheme.success)
                                  : const Icon(Icons.play_circle_outline,
                                      color: AppTheme.primary),
                              onTap: () {
                                // Open materi
                              },
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}
