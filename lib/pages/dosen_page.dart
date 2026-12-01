import 'package:flutter/material.dart';

import '../main.dart';
import 'dosen_api.dart';
import 'dosen_form_page.dart';

class DosenPage extends StatefulWidget {
  const DosenPage({super.key});

  @override
  State<DosenPage> createState() => _DosenPageState();
}

class _DosenPageState extends State<DosenPage> {
  final DosenApi _api = DosenApi();
  final TextEditingController _search = TextEditingController();
  List<Dosen> _items = [];
  bool _loading = true;
  String? _error;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await _api.getDosen();
      if (!mounted) return;
      setState(() { _items = result; _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _loading = false; });
    }
  }

  List<Dosen> get _filtered {
    if (_keyword.trim().isEmpty) return _items;
    final q = _keyword.toLowerCase();
    return _items.where((d) => d.nama.toLowerCase().contains(q) || d.kode.toLowerCase().contains(q)).toList();
  }

  Future<void> _openForm([Dosen? dosen]) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => DosenFormPage(dosen: dosen)));
    if (saved == true) {
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(dosen == null ? 'Data dosen ditambahkan.' : 'Data dosen diperbarui.')));
    }
  }

  Future<void> _delete(Dosen dosen) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data dosen?'),
        content: Text('Data ${dosen.nama} akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), style: FilledButton.styleFrom(backgroundColor: Colors.red), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _api.deleteDosen(dosen.id);
      await _load();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString()), backgroundColor: Colors.red));
    }
  }

  void _detail(Dosen d) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 25),
          child: ListView(shrinkWrap: true, children: [
            CircleAvatar(radius: 32, backgroundColor: const Color(0xFFE8EDFF), child: Text(d.nama.isEmpty ? 'D' : d.nama[0].toUpperCase(), style: const TextStyle(color: kPrimary, fontSize: 25, fontWeight: FontWeight.bold))),
            const SizedBox(height: 12),
            Center(child: Text(d.nama, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: kNavy))),
            const SizedBox(height: 18),
            for (final entry in <String, String>{
              'ID Dosen': d.id, 'Kode Dosen': d.kode, 'NIP': d.nip,
              'Jabatan Fungsional': d.jabatanFungsional, 'Status Prodi': d.statusProdi,
              'Pendidikan Terakhir': d.pendidikanTerakhir, 'Status Aktivitas': d.statusAktivitas,
              'Tahun Lulus': d.tahunLulus, 'Jenis Kelamin': d.jenisKelamin,
              'Nomor HP': d.noHp, 'Agama': d.agama,
            }.entries)
              if (entry.value.isNotEmpty)
                ListTile(dense: true, title: Text(entry.key, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)), subtitle: Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w600))),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Dosen'),
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF3157D5), Color(0xFF193A9C)]),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
          child: SafeArea(bottom: false, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.people_alt_outlined, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Expanded(child: Text('Data Dosen TRPL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 21))),
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh, color: Colors.white)),
            ]),
            const SizedBox(height: 12),
            Text(_loading ? 'Memuat data dosen...' : 'Total ${_items.length} dosen terdaftar', style: const TextStyle(color: Colors.white70)),
          ])),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _keyword = value),
            decoration: InputDecoration(
              hintText: 'Cari nama atau kode dosen',
              prefixIcon: const Icon(Icons.search, color: kPrimary),
              suffixIcon: _keyword.isEmpty ? null : IconButton(onPressed: () { _search.clear(); setState(() => _keyword = ''); }, icon: const Icon(Icons.close)),
            ),
          ),
        ),
        Expanded(child: _content()),
      ]),
    );
  }

  Widget _content() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 45, color: Colors.redAccent),
          const SizedBox(height: 12),
          const Text('Data belum dapat dimuat', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
        ]),
      ));
    }
    if (_filtered.isEmpty) return const Center(child: Text('Data dosen tidak ditemukan.'));
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 5, 18, 100),
        itemCount: _filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final d = _filtered[index];
          return Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              onTap: () => _detail(d),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: CircleAvatar(backgroundColor: const Color(0xFFE8EDFF), child: Text(d.nama.isEmpty ? 'D' : d.nama[0].toUpperCase(), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold))),
              title: Text(d.nama, style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy)),
              subtitle: Text('Kode: ${d.kode.isEmpty ? '-' : d.kode}'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _openForm(d);
                  if (value == 'delete') _delete(d);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
