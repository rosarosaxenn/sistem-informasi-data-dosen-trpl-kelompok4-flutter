import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dosen_api.dart';

/// Halaman "Integrasi API": dashboard monitoring yang mencocokkan
///   - Dosen lokal (Kelompok 4)
///   - Mata Kuliah (Kelompok 3)  -> untuk Kode MK
///   - Jadwal + Pengampu (Kelompok 2) -> untuk jadwal mengajar
/// berdasarkan kode dosen.
class IntegrasiPage extends StatefulWidget {
  const IntegrasiPage({super.key});

  @override
  State<IntegrasiPage> createState() => _IntegrasiPageState();
}

class _IntegrasiPageState extends State<IntegrasiPage> {
  // ---------------------------------------------------------------
  // Konfigurasi
  // ---------------------------------------------------------------
  static const String _matkulEndpoint =
      'https://api-data-dosen-trpl-kelompok-4.hostless.app/matkul_proxy.php?path=matkul';
  static const String _jadwalEndpoint =
      'https://api.jsdwaltrpl.my.id/api/v1/jadwal';
  static const String _dosenK2Endpoint =
      'https://api.jsdwaltrpl.my.id/api/v1/dosen';

  // Dipakai hanya untuk kartu status "API Pengampu". Sesuaikan jika path
  // endpoint pengampu Kelompok 2 berbeda.
  static const String _pengampuEndpoint =
      'https://api.jsdwaltrpl.my.id/api/v1/pengampu';

  static const Duration _timeout = Duration(seconds: 30);

  static const Color _primaryBlue = Color(0xFF2864E8);
  static const Color _textNavy = Color(0xFF17365D);
  static const Color _line = Color(0xFFDCE6F8);

  // ---------------------------------------------------------------
  // State
  // ---------------------------------------------------------------
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  bool _loading = true;
  bool? _dbOk;
  bool? _matkulOk;
  bool? _dosenOk;
  bool? _pengampuOk;
  bool? _jadwalOk;

  List<_DosenRow> _rows = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------
  // Pengambilan data
  // ---------------------------------------------------------------

  Future<dynamic> _getJson(Uri uri, {Map<String, String>? headers}) async {
    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
      if (headers != null) ...headers,
    }).timeout(_timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  /// Mencari list objek di dalam response, termasuk yang bersarang
  /// seperti {"data": [...]}. Mengembalikan list kosong jika tidak ada.
  List<Map<String, dynamic>> _rowsOf(dynamic value, [int depth = 0]) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (value is Map && depth < 3) {
      for (final nested in value.values) {
        if (nested is List || nested is Map) {
          final rows = _rowsOf(nested, depth + 1);
          if (rows.isNotEmpty) return rows;
        }
      }
    }
    return [];
  }

  /// Memakai DosenApi (sama seperti halaman Data Dosen) supaya API key
  /// dan format response-nya konsisten.
  Future<List<Map<String, dynamic>>> _fetchLocalDosen() async {
    final list = await DosenApi().getDosen();
    return list
        .map(
          (d) => <String, dynamic>{
        'kode_dosen': d.kode,
        'nama': d.nama,
        'nip': d.nip,
      },
    )
        .toList();
  }

  Future<List<Map<String, dynamic>>> _fetchMatkul() async {
    return _rowsOf(await _getJson(Uri.parse(_matkulEndpoint)));
  }

  /// API jadwal memakai pagination (meta.total_pages), jadi semua halaman
  /// diambil. Halaman 2..N diambil paralel.
  Future<List<Map<String, dynamic>>> _fetchJadwal() async {
    Uri pageUri(int page) => Uri.parse(_jadwalEndpoint).replace(
      queryParameters: {'per_page': '100', 'page': '$page'},
    );

    final first = await _getJson(pageUri(1));
    final rows = _rowsOf(first);

    var totalPages = 1;
    if (first is Map && first['meta'] is Map) {
      totalPages = (first['meta']['total_pages'] as num?)?.toInt() ?? 1;
    }
    if (totalPages > 60) totalPages = 60;

    if (totalPages > 1) {
      final rest = await Future.wait([
        for (var p = 2; p <= totalPages; p++) _getJson(pageUri(p)),
      ]);
      for (final body in rest) {
        rows.addAll(_rowsOf(body));
      }
    }
    return rows;
  }

  Future<List<Map<String, dynamic>>> _fetchPing(String url) async {
    return _rowsOf(await _getJson(Uri.parse(url)));
  }

  Future<List<Map<String, dynamic>>?> _safe(
      Future<List<Map<String, dynamic>>> Function() task,
      void Function(bool ok) mark,
      ) async {
    try {
      final result = await task();
      if (mounted) setState(() => mark(true));
      return result;
    } catch (_) {
      if (mounted) setState(() => mark(false));
      return null;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _dbOk = null;
      _matkulOk = null;
      _dosenOk = null;
      _pengampuOk = null;
      _jadwalOk = null;
    });

    final results = await Future.wait([
      _safe(_fetchLocalDosen, (ok) => _dbOk = ok),
      _safe(_fetchMatkul, (ok) => _matkulOk = ok),
      _safe(_fetchJadwal, (ok) => _jadwalOk = ok),
      _safe(() => _fetchPing(_dosenK2Endpoint), (ok) => _dosenOk = ok),
      _safe(() => _fetchPing(_pengampuEndpoint), (ok) => _pengampuOk = ok),
    ]);

    if (!mounted) return;

    final local = results[0] ?? const <Map<String, dynamic>>[];
    final matkul = results[1] ?? const <Map<String, dynamic>>[];
    final jadwal = results[2] ?? const <Map<String, dynamic>>[];

    setState(() {
      _rows = _combine(local, matkul, jadwal);
      _loading = false;
    });
  }

  // ---------------------------------------------------------------
  // Pencocokan data
  // ---------------------------------------------------------------

  String _str(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  int _int(Map<String, dynamic> map, String key) =>
      int.tryParse((map[key] ?? '').toString()) ?? 0;

  String _norm(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  List<_DosenRow> _combine(
      List<Map<String, dynamic>> local,
      List<Map<String, dynamic>> matkul,
      List<Map<String, dynamic>> jadwal,
      ) {
    // Jadikan API Mata Kuliah sebagai sumber utama nama dan kode MK.
    // id pada API Mata Kuliah berbentuk String, sedangkan id_matkul
    // pada API Jadwal dapat berbentuk angka. Keduanya dinormalisasi
    // menjadi String sebelum dicocokkan.
    final matkulById = <String, Map<String, dynamic>>{};
    final matkulByKode = <String, Map<String, dynamic>>{};

    for (final m in matkul) {
      final id = _str(m, ['id', 'id_matkul']);
      final kode = _str(m, ['kode_matkul', 'kode']).toUpperCase();

      if (id.isNotEmpty) {
        matkulById[id] = m;
      }
      if (kode.isNotEmpty) {
        matkulByKode[kode] = m;
      }
    }

    final byDosen = <String, List<_Teaching>>{};
    for (final j in jadwal) {
      final kodeDosen = _str(j, ['kode_dosen']).toUpperCase();
      if (kodeDosen.isEmpty) continue;

      final idMatkul = _str(j, ['id_matkul']);
      final kodeJadwal = _str(j, ['kode_matkul']).toUpperCase();

      // Prioritas pencocokan: id_matkul, kemudian kode_matkul.
      final masterMatkul = (idMatkul.isNotEmpty
              ? matkulById[idMatkul]
              : null) ??
          (kodeJadwal.isNotEmpty ? matkulByKode[kodeJadwal] : null);

      // Nama dan kode terbaru diambil dari API Mata Kuliah.
      // Data dari API Jadwal hanya menjadi fallback jika pasangan
      // pada API Mata Kuliah tidak ditemukan.
      final namaMk = masterMatkul == null
          ? _str(j, ['nama_matkul'])
          : _str(masterMatkul, ['nama_matkul', 'nama']);
      final kodeMk = masterMatkul == null
          ? _str(j, ['kode_matkul'])
          : _str(masterMatkul, ['kode_matkul', 'kode']);

      final kelas = _str(j, ['nama_kelas']);
      final pengampu = _str(j, ['id_pengampu']);

      byDosen.putIfAbsent(kodeDosen, () => []).add(
        _Teaching(
          matkul: namaMk.isNotEmpty ? namaMk : '(Nama mata kuliah tidak tersedia)',
          kodeMk: kodeMk.isNotEmpty ? kodeMk : '-',
          kelas: kelas,
          semester: _int(j, 'semester_kuliah'),
          hari: _str(j, ['hari']),
          waktu:
              '${_str(j, ['jam_mulai'])} - ${_str(j, ['jam_selesai'])}',
          ruang: _str(j, ['kode_ruang']),
          pengampuKey: pengampu.isNotEmpty
              ? pengampu
              : '${idMatkul.isNotEmpty ? idMatkul : kodeMk}|$kelas',
        ),
      );
    }

    final result = <_DosenRow>[];
    for (final d in local) {
      final kode = _str(d, ['kode_dosen', 'kode']).toUpperCase();
      final items = List<_Teaching>.from(byDosen[kode] ?? const []);
      items.sort((a, b) {
        final bySem = a.semester.compareTo(b.semester);
        if (bySem != 0) return bySem;
        final byName = a.matkul.compareTo(b.matkul);
        if (byName != 0) return byName;
        return a.kelas.compareTo(b.kelas);
      });

      result.add(
        _DosenRow(
          kode: kode,
          nama: _str(d, ['nama_dosen', 'nama', 'name']),
          nip: _str(d, ['nip', 'NIP']),
          items: items,
        ),
      );
    }

    result.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
    return result;
  }

  List<_DosenRow> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _rows;
    return _rows.where((row) {
      if (row.nama.toLowerCase().contains(q)) return true;
      if (row.kode.toLowerCase().contains(q)) return true;
      if (row.nip.toLowerCase().contains(q)) return true;
      return row.items.any((t) => t.matkul.toLowerCase().contains(q));
    }).toList();
  }

  // ---------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth - 50;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 20, 25, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(contentWidth < 560),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: LinearProgressIndicator(minHeight: 3),
                      ),
                    const SizedBox(height: 18),
                    _statCards(contentWidth),
                    const SizedBox(height: 18),
                    _statusPanel(contentWidth),
                    const SizedBox(height: 18),
                    _listHeader(filtered.length),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverToBoxAdapter(child: _emptyList())
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _dosenCard(filtered[index]),
                    ),
                    childCount: filtered.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        );
      },
    );
  }

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6ECF8)),
      ),
      child: child,
    );
  }

  Widget _header(bool narrow) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Integrasi API',
                style: TextStyle(
                  color: _textNavy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Monitoring dan pencocokan data dosen, mata kuliah, serta jadwal perkuliahan.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (!narrow)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 7, color: _primaryBlue),
                SizedBox(width: 6),
                Text(
                  'Sistem Integrasi Data',
                  style: TextStyle(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        IconButton(
          tooltip: 'Muat ulang data',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh, color: _textNavy),
        ),
      ],
    );
  }

  // ----- Kartu statistik -----

  Widget _statCards(double width) {
    final foundCount = _rows.where((r) => r.items.isNotEmpty).length;
    final pengajaran = _rows
        .expand((r) => r.items.map((t) => t.pengampuKey))
        .toSet()
        .length;
    final jadwalCount = _rows.fold<int>(0, (sum, r) => sum + r.items.length);

    String v(int n) => _loading ? '…' : '$n';

    final cardWidth = width >= 900
        ? (width - 3 * 14) / 4
        : width >= 480
        ? (width - 14) / 2
        : width;

    final items = [
      (Icons.groups, const Color(0xFFE6EDFF), _primaryBlue, 'Total Dosen Lokal',
      v(_rows.length)),
      (Icons.check, const Color(0xFFDDF7E8), Colors.green.shade700,
      'Dosen Ditemukan', v(foundCount)),
      (Icons.menu_book, const Color(0xFFFFEBDD), Colors.orange.shade800,
      'Total Pengajaran', v(pengajaran)),
      (Icons.event_note, const Color(0xFFEEE8FF), const Color(0xFF6B4FD8),
      'Total Jadwal Dosen', v(jadwalCount)),
    ];

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final item in items)
          SizedBox(
            width: cardWidth,
            child: _card(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: item.$2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.$1, color: item.$3, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$4,
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.$5,
                          style: const TextStyle(
                            color: _textNavy,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ----- Status koneksi -----

  Widget _statusPill(bool? ok) {
    final Color bg;
    final Color fg;
    final String label;
    if (ok == null) {
      bg = const Color(0xFFEDF1F7);
      fg = Colors.blueGrey;
      label = 'Memeriksa...';
    } else if (ok) {
      bg = const Color(0xFFDDF7E8);
      fg = Colors.green.shade800;
      label = 'Terhubung';
    } else {
      bg = const Color(0xFFFFE5E5);
      fg = Colors.red.shade700;
      label = 'Gagal';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 6, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPanel(double width) {
    final cardWidth = width >= 900
        ? (width - 40 - 4 * 10) / 5
        : width >= 600
        ? (width - 40 - 2 * 10) / 3
        : (width - 40 - 10) / 2;

    final sources = [
      ('Database Dosen Lokal', _dbOk),
      ('API Mata Kuliah', _matkulOk),
      ('API Dosen', _dosenOk),
      ('API Pengampu', _pengampuOk),
      ('API Jadwal', _jadwalOk),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Koneksi API',
            style: TextStyle(
              color: _textNavy,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Memantau koneksi seluruh sumber data integrasi.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 10),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in sources)
                Container(
                  width: cardWidth,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FBFE),
                    border: Border.all(color: _line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.$1,
                        style: const TextStyle(
                          color: _textNavy,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _statusPill(s.$2),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Data API Kelompok 2 dan Kelompok 3 ditampilkan berdasarkan respons yang berhasil diterima. '
                'Status koneksi menunjukkan hasil request, bukan jaminan seluruh data memiliki pasangan.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ----- Daftar dosen -----

  Widget _listHeader(int shown) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data Integrasi Dosen',
                      style: TextStyle(
                        color: _textNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Daftar dosen lokal beserta mata kuliah dan jadwal mengajar hasil pencocokan API.',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_rows.length} Dosen',
                  style: const TextStyle(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: 'Cari nama dosen, kode dosen, atau mata kuliah...',
              hintStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Menampilkan $shown dosen',
              style: const TextStyle(color: Colors.blueGrey, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyList() {
    final text = _loading
        ? 'Memuat data integrasi...'
        : _dbOk == false
        ? 'Data dosen lokal gagal dimuat. Periksa koneksi lalu tekan tombol muat ulang.'
        : 'Tidak ada dosen yang cocok dengan pencarian.';

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts =
    name.split(RegExp(r'[\s,]+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Widget _countChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FB),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _textNavy,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _foundChip(bool found) {
    final bg = found ? const Color(0xFFDDF7E8) : const Color(0xFFFFEFD6);
    final fg = found ? Colors.green.shade800 : Colors.orange.shade800;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        found ? '✓ Ditemukan' : 'Belum ditemukan',
        style: TextStyle(
          color: fg,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _dosenCard(_DosenRow row) {
    final found = row.items.isNotEmpty;

    return _card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            spacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF0FF),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      _initials(row.nama),
                      style: const TextStyle(
                        color: _primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.nama.isEmpty ? '(Tanpa nama)' : row.nama,
                          style: const TextStyle(
                            color: _textNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${row.kode.isEmpty ? '-' : row.kode}'
                              '  •  NIP: ${row.nip.isEmpty ? '-' : row.nip}',
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _countChip('${row.matkulCount} Mata Kuliah'),
                  _countChip('${row.items.length} Jadwal'),
                  _foundChip(found),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!found)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBFE),
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                children: [
                  Text(
                    'Data pengajaran belum ditemukan',
                    style: TextStyle(
                      color: _textNavy,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Dosen ini belum memiliki pasangan data berdasarkan kode dosen pada API Pengampu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey, fontSize: 10),
                  ),
                ],
              ),
            )
          else ...[
            const Text(
              'DETAIL MATA KULIAH DAN JADWAL MENGAJAR',
              style: TextStyle(
                color: _textNavy,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            _teachTable(row.items),
          ],
        ],
      ),
    );
  }

  Widget _teachTable(List<_Teaching> items) {
    const headStyle = TextStyle(
      color: _textNavy,
      fontWeight: FontWeight.bold,
      fontSize: 9,
    );
    const cellStyle = TextStyle(color: _textNavy, fontSize: 10);

    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      child: child,
    );
    Widget text(String value, [TextStyle style = cellStyle]) =>
        cell(Text(value, style: style));

    Widget roomChip(String room) => cell(
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFEEE8FF),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            room.isEmpty ? '-' : room,
            style: const TextStyle(
              color: Color(0xFF5B3FD4),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 780 ? 780.0 : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Table(
              columnWidths: const {
                0: FixedColumnWidth(44),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(1.4),
                4: FlexColumnWidth(1.1),
                5: FlexColumnWidth(1.2),
                6: FlexColumnWidth(2.2),
                7: FlexColumnWidth(1.3),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF3FB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  children: [
                    text('No.', headStyle),
                    text('Mata Kuliah', headStyle),
                    text('Kode MK', headStyle),
                    text('Kelas', headStyle),
                    text('Semester', headStyle),
                    text('Hari', headStyle),
                    text('Waktu', headStyle),
                    text('Ruangan', headStyle),
                  ],
                ),
                for (var i = 0; i < items.length; i++)
                  TableRow(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFEDF1F9)),
                      ),
                    ),
                    children: [
                      text('${i + 1}'),
                      text(items[i].matkul,
                          cellStyle.copyWith(fontWeight: FontWeight.w600)),
                      text(items[i].kodeMk),
                      text(items[i].kelas),
                      text('${items[i].semester}'),
                      text(items[i].hari),
                      text(items[i].waktu),
                      roomChip(items[i].ruang),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------
// Model
// -----------------------------------------------------------------

class _Teaching {
  final String matkul;
  final String kodeMk;
  final String kelas;
  final int semester;
  final String hari;
  final String waktu;
  final String ruang;
  final String pengampuKey;

  const _Teaching({
    required this.matkul,
    required this.kodeMk,
    required this.kelas,
    required this.semester,
    required this.hari,
    required this.waktu,
    required this.ruang,
    required this.pengampuKey,
  });
}

class _DosenRow {
  final String kode;
  final String nama;
  final String nip;
  final List<_Teaching> items;

  const _DosenRow({
    required this.kode,
    required this.nama,
    required this.nip,
    required this.items,
  });

  /// Jumlah mata kuliah = jumlah pengampu unik (kelas + mata kuliah).
  /// Satu pengampu bisa punya lebih dari satu jadwal (beberapa sesi).
  int get matkulCount => items.map((t) => t.pengampuKey).toSet().length;
}