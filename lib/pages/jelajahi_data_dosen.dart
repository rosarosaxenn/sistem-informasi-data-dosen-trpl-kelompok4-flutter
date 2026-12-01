import 'package:flutter/material.dart';

import 'dosen_api.dart';

const Color _navy = Color(0xFF102F55);
const Color _primary = Color(0xFF2563EB);
const Color _background = Color(0xFFF3F7FC);
const Color _muted = Color(0xFF718096);

/// Halaman Jelajahi Data Dosen.
/// Data diambil langsung dari GET /api/dosen, sehingga seluruh data dosen
/// yang tersedia di server akan ditampilkan tanpa menulis data secara manual.
class JelajahiDataDosenPage extends StatefulWidget {
  const JelajahiDataDosenPage({super.key});

  @override
  State<JelajahiDataDosenPage> createState() => _JelajahiDataDosenPageState();
}

class _JelajahiDataDosenPageState extends State<JelajahiDataDosenPage> {
  final DosenApi _api = DosenApi();
  final TextEditingController _searchController = TextEditingController();

  List<Dosen> _allDosen = [];
  bool _loading = true;
  String? _error;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _loadDosen();
    _searchController.addListener(() {
      setState(() => _keyword = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDosen() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    try {
      final result = await _api.getDosen();
      if (!mounted) return;
      setState(() {
        _allDosen = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Dosen> get _filteredDosen {
    if (_keyword.isEmpty) return _allDosen;
    return _allDosen.where((d) {
      final text = [
        d.nama, d.kode, d.nip, d.jabatanFungsional, d.statusProdi,
        d.pendidikanTerakhir, d.statusAktivitas, d.jenisKelamin,
        d.agama, d.tahunLulus,
      ].join(' ').toLowerCase();
      return text.contains(_keyword);
    }).toList();
  }

  bool _isActive(Dosen d) {
    final value = d.statusAktivitas.toLowerCase().trim();
    return value.contains('aktif') && !value.contains('tidak');
  }

  int get _activeCount => _allDosen.where(_isActive).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: const Row(
          children: [
            _BrandMark(),
            SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TRPL POLMED', style: TextStyle(color: _navy, fontSize: 16, fontWeight: FontWeight.w800)),
                Text('Data Dosen & Informasi Prodi', style: TextStyle(color: _muted, fontSize: 10)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _loadDosen,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Muat ulang'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDosen,
        child: _loading
            ? const _LoadingView()
            : _error != null
                ? _ErrorView(message: _error!, onRetry: _loadDosen)
                : _content(),
      ),
    );
  }

  Widget _content() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
      children: [
        _summaryCards(),
        const SizedBox(height: 34),
        const Text('DIREKTORI AKADEMIK', style: TextStyle(color: _primary, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        const Text('Daftar Tenaga Pendidik', style: TextStyle(color: _navy, fontSize: 27, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        Row(
          children: [
            const Expanded(child: Text('Informasi dosen Program Studi TRPL Politeknik Negeri Medan.', style: TextStyle(color: _muted, fontSize: 12))),
            Text('${_filteredDosen.length} data tersedia', style: const TextStyle(color: _navy, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 18),
        _tableCard(),
        const SizedBox(height: 28),
        _adminBanner(),
      ],
    );
  }

  Widget _summaryCards() {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 650;
      final cards = [
        _SummaryCard(icon: Icons.people_alt_rounded, title: 'Total Data Dosen', value: '${_allDosen.length}', subtitle: 'Tenaga pendidik terdaftar', color: _primary),
        _SummaryCard(icon: Icons.check_circle_outline_rounded, title: 'Dosen Aktif', value: '$_activeCount', subtitle: 'Status aktivitas aktif', color: const Color(0xFF16A34A)),
      ];
      if (wide) {
        return Row(children: [Expanded(child: cards[0]), const SizedBox(width: 16), Expanded(child: cards[1])]);
      }
      return Column(children: [cards[0], const SizedBox(height: 13), cards[1]]);
    });
  }

  Widget _tableCard() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE1E8F1)), boxShadow: const [BoxShadow(color: Color(0x080F2F55), blurRadius: 18, offset: Offset(0, 6))]),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, NIP, atau kode dosen...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, color: _primary),
                    suffixIcon: _keyword.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: _searchController.clear),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _primary, width: 1.5)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: () => setState(() => _keyword = _searchController.text.trim().toLowerCase()),
                icon: const Icon(Icons.search, size: 17),
                label: const Text('Cari Dosen'),
                style: FilledButton.styleFrom(backgroundColor: _primary, padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11))),
              ),
            ]),
          ),
          const Divider(height: 1, color: Color(0xFFEDF1F6)),
          if (_filteredDosen.isEmpty)
            const Padding(padding: EdgeInsets.all(35), child: Column(children: [Icon(Icons.person_search_outlined, size: 38, color: _muted), SizedBox(height: 10), Text('Data dosen tidak ditemukan', style: TextStyle(color: _navy, fontWeight: FontWeight.w700)), SizedBox(height: 4), Text('Coba gunakan nama, NIP, atau kode dosen lain.', style: TextStyle(color: _muted, fontSize: 12))]))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                headingRowHeight: 55,
                dataRowMinHeight: 65,
                dataRowMaxHeight: 78,
                horizontalMargin: 17,
                columnSpacing: 27,
                dividerThickness: 0.5,
                columns: const [
                  DataColumn(label: _Header('NO.')),
                  DataColumn(label: _Header('KODE DOSEN')),
                  DataColumn(label: _Header('NIP')),
                  DataColumn(label: _Header('NAMA DOSEN')),
                  DataColumn(label: _Header('JABATAN')),
                  DataColumn(label: _Header('STATUS PRODI')),
                  DataColumn(label: _Header('PENDIDIKAN')),
                  DataColumn(label: _Header('JENIS KELAMIN')),
                  DataColumn(label: _Header('AGAMA')),
                  DataColumn(label: _Header('TAHUN LULUS')),
                  DataColumn(label: _Header('AKTIVITAS')),
                  DataColumn(label: _Header('NO. HP')),
                ],
                rows: List.generate(_filteredDosen.length, (index) {
                  final d = _filteredDosen[index];
                  return DataRow(cells: [
                    DataCell(Text('${index + 1}', style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600))),
                    DataCell(_CodeBadge(d.kode)),
                    DataCell(_CellText(d.nip)),
                    DataCell(SizedBox(width: 190, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d.nama, style: const TextStyle(color: _navy, fontSize: 12, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis), const SizedBox(height: 3), const Text('Dosen TRPL', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10))]))),
                    DataCell(_CellText(d.jabatanFungsional)),
                    DataCell(_CellText(d.statusProdi)),
                    DataCell(_CellText(d.pendidikanTerakhir)),
                    DataCell(_CellText(d.jenisKelamin)),
                    DataCell(_CellText(d.agama)),
                    DataCell(_CellText(d.tahunLulus)),
                    DataCell(_StatusBadge(active: _isActive(d), label: d.statusAktivitas)),
                    DataCell(_CellText(d.noHp)),
                  ]);
                }),
              ),
            ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFEDF1F6)))),
            child: Text('Menampilkan ${_filteredDosen.length} dari ${_allDosen.length} data dosen', style: const TextStyle(color: _muted, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _adminBanner() => Container(
    padding: const EdgeInsets.all(23),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF102F55), Color(0xFF1D477B)]), borderRadius: BorderRadius.circular(20)),
    child: LayoutBuilder(builder: (context, constraints) {
      final text = const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pengelolaan Data Dosen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19)),
        SizedBox(height: 8),
        Text('Akses administrator hanya diperuntukkan bagi pengelola sistem.', style: TextStyle(color: Color(0xFFD7E5FF), fontSize: 12)),
      ]);
      final button = OutlinedButton.icon(
        onPressed: () => Navigator.pushNamed(context, '/login'),
        icon: const Icon(Icons.login_rounded, size: 17),
        label: const Text('Login sebagai Admin'),
        style: OutlinedButton.styleFrom(foregroundColor: _navy, backgroundColor: Colors.white, side: BorderSide.none, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      );
      if (constraints.maxWidth > 580) return Row(children: [Expanded(child: text), const SizedBox(width: 15), button]);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 17), button]);
    }),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(12)), child: const Text('T', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 23)));
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  const _SummaryCard({required this.icon, required this.title, required this.value, required this.subtitle, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE1E8F1)), borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Container(width: 54, height: 54, decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 27)),
      const SizedBox(width: 16),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: color, fontSize: 27, fontWeight: FontWeight.w800)),
        Text(subtitle, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
      ]),
    ]),
  );
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.4));
}

class _CellText extends StatelessWidget {
  final String value;
  const _CellText(this.value);
  @override
  Widget build(BuildContext context) => SizedBox(width: 105, child: Text(value.isEmpty ? 'Belum diisi' : value, style: const TextStyle(color: Color(0xFF52627A), fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis));
}

class _CodeBadge extends StatelessWidget {
  final String value;
  const _CodeBadge(this.value);
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFEEF4FF), borderRadius: BorderRadius.circular(7)), child: Text(value.isEmpty ? 'N/A' : value, style: const TextStyle(color: _primary, fontSize: 11, fontWeight: FontWeight.w800)));
}

class _StatusBadge extends StatelessWidget {
  final bool active;
  final String label;
  const _StatusBadge({required this.active, required this.label});
  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF16A34A) : const Color(0xFFDC8A16);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 6), Text(label.isEmpty ? 'Tidak diketahui' : label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700))]));
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) => const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: _primary), SizedBox(height: 14), Text('Mengambil seluruh data dosen...', style: TextStyle(color: _muted, fontSize: 12))]));
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(28), children: [const SizedBox(height: 90), const Icon(Icons.cloud_off_rounded, size: 55, color: Color(0xFFDC6262)), const SizedBox(height: 15), const Center(child: Text('Data dosen gagal dimuat', style: TextStyle(color: _navy, fontSize: 18, fontWeight: FontWeight.w800))), const SizedBox(height: 8), Center(child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 12))), const SizedBox(height: 20), Center(child: FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')))]);
}
