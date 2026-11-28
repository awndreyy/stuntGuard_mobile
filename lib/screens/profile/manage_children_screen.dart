import 'package:flutter/material.dart';

import '../../models/balita.dart';
import '../../services/balita_service.dart';
import 'add_child_screen.dart';
import 'widgets/dot_pattern_painter.dart';
import 'widgets/profile_header.dart';

class ManageChildrenScreen extends StatefulWidget {
  const ManageChildrenScreen({super.key});

  @override
  State<ManageChildrenScreen> createState() => _ManageChildrenScreenState();
}

class _ManageChildrenScreenState extends State<ManageChildrenScreen> {
  final _service = BalitaService();

  List<Balita> _children = [];
  bool _loading = true;
  String? _error;

  // Palet warna sesuai desain StuntGuard
  static const Color _primary = Color(0xFFA8224A);
  static const Color _surface = Color(0xFFFFFDF9);
  static const Color _surfaceContainer = Color(0xFFFFFFFF);
  static const Color _onSurface = Color(0xFF1F1A1C);
  static const Color _onSurfaceVariant = Color(0xFF6B5E62);
  static const Color _outlineVariant = Color(0xFFE6DFDC);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final children = await _service.fetchChildren();
      if (!mounted) return;
      setState(() => _children = children);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Balita? child]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddChildScreen(service: _service, child: child),
      ),
    );
    if (changed == true) _refresh();
  }

  Future<void> _delete(Balita child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data anak?'),
        content: Text(
          'Data ${child.nama} akan dihapus. Anak yang sudah memiliki riwayat pengukuran tidak dapat dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.deleteChild(child.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data anak berhasil dihapus.')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          // Pola titik-titik halus pada latar (surface-pattern)
          const Positioned.fill(
            child: CustomPaint(painter: DotPatternPainter()),
          ),

          // Konten utama dengan RefreshIndicator
          RefreshIndicator(
            color: _primary,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ProfileHeader(
                    badge: 'Kelola Anak',
                    title: 'Data Anak',
                    highlight: 'Si Kecil Terpantau!',
                    description: 'Pantau tumbuh kembang dan riwayat gizi si kecil dalam satu tempat.',
                    showBackButton: true,
                  ),

                  // Main Content Area
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.22, 0.5],
                        colors: [
                          Color(0xB8F7E5EA),
                          Color(0x38F7E5EA),
                          Color(0x00FFFDF9),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),

                        // Daftar Anak Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Text(
                              'Daftar Anak',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: _onSurface,
                              ),
                            ),
                            Text(
                              '${_children.length} anak',
                              style: const TextStyle(
                                fontSize: 12,
                                color: _onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Body Content (Loading / Error / Empty / List)
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 64),
                            child: Center(
                              child: CircularProgressIndicator(color: _primary),
                            ),
                          )
                        else if (_error != null)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: _surfaceContainer,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: _outlineVariant),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  size: 44,
                                  color: _onSurfaceVariant,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: _onSurface,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: _refresh,
                                  child: const Text(
                                    'Coba Lagi',
                                    style: TextStyle(
                                      color: _primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (_children.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 64),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.child_care_outlined,
                                  size: 52,
                                  color: _primary,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Belum ada data anak',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _onSurface,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Tekan Tambah Anak untuk mendaftarkan anak.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: _children.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final child = _children[index];
                              return _ChildModernCard(
                                child: child,
                                onEdit: () => _openForm(child),
                                onDelete: () => _delete(child),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Button (+ Tambah Anak)
          Positioned(
            right: 20,
            bottom: 24,
            child: Material(
              color: _primary,
              borderRadius: BorderRadius.circular(16),
              elevation: 6,
              shadowColor: const Color(0x47A8224A),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openForm(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Anak',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildModernCard extends StatelessWidget {
  final Balita child;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ChildModernCard({
    required this.child,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color _primary = Color(0xFFA8224A);
  static const Color _primaryContainer = Color(0xFFF7E5EA);
  static const Color _surface = Color(0xFFFFFDF9);
  static const Color _surfaceContainer = Color(0xFFFFFFFF);
  static const Color _onSurface = Color(0xFF1F1A1C);
  static const Color _onSurfaceVariant = Color(0xFF6B5E62);
  static const Color _outlineVariant = Color(0xFFE6DFDC);
  static const Color _errorColor = Color(0xFFBA1A1A);

  @override
  Widget build(BuildContext context) {
    final isMale = child.jenisKelamin.toLowerCase().contains('laki');

    return Container(
      decoration: BoxDecoration(
        color: _surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Header: Avatar + Name + Code
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _primaryContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: _surface, width: 3),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.child_care_outlined,
                    color: _primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: _onSurface,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _outlineVariant),
                        ),
                        child: Text(
                          child.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: _onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Child Attributes Grid
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                _AttributeRow(
                  icon: isMale ? Icons.male : Icons.female,
                  label: 'Jenis kelamin',
                  value: child.jenisKelamin,
                ),
                const SizedBox(height: 8),
                _AttributeRow(
                  icon: Icons.cake_outlined,
                  label: 'Tanggal lahir',
                  value: child.tanggalLahir,
                ),
                const SizedBox(height: 8),
                _AttributeRow(
                  icon: Icons.show_chart,
                  label: 'Riwayat pengukuran',
                  value: '${child.jumlahPengukuran}',
                ),
              ],
            ),
          ),

          // Card Footer Actions
          Container(
            decoration: const BoxDecoration(
              color: Color(0x99FFFDF9),
              border: Border(top: BorderSide(color: _outlineVariant)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onEdit,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: _primary),
                        SizedBox(width: 6),
                        Text(
                          'Ubah',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onDelete,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: _errorColor,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Hapus',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _errorColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttributeRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AttributeRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xB3E6DFDC)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFFA8224A)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B5E62)),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F1A1C),
            ),
          ),
        ],
      ),
    );
  }
}
