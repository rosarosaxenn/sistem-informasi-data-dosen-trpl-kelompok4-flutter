import 'package:flutter/material.dart';
import 'dosen_api.dart';

class DosenFormPage extends StatefulWidget {
  final Dosen? dosen;

  const DosenFormPage({super.key, this.dosen});

  @override
  State<DosenFormPage> createState() => _DosenFormPageState();
}

class _DosenFormPageState extends State<DosenFormPage> {
  final _formKey = GlobalKey<FormState>();
  final DosenApi _api = DosenApi();
  final Map<String, TextEditingController> _controllers = {};

  String? _jabatanFungsional;
  String? _statusProdi;
  String? _statusAktivitas;
  String? _pendidikanTerakhir;
  String? _jenisKelamin;
  String? _agama;

  bool _saving = false;
  bool get _isEdit => widget.dosen != null;

  static const Color _navy = Color(0xFF172B4D);
  static const Color _blue = Color(0xFF2864E8);

  // Pemetaan nama pilihan dengan ID dari database
  static const Map<String, String> _jabatanIds = {
    'Asisten Ahli': '1',
    'Lektor': '2',
    'Lektor Kepala': '3',
  };

  static const Map<String, String> _statusProdiIds = {
    'Dosen Tetap': '1',
    'Tidak Tetap': '2',
  };

  static const Map<String, String> _statusAktivitasIds = {
    'Aktif': '1',
    'Tidak Aktif': '2',
  };

  static const Map<String, String> _pendidikanIds = {
    'S2': '1',
    'S3': '2',
  };

  static const Map<String, String> _agamaIds = {
    'Islam': '1',
    'Kristen': '2',
  };

  @override
  void initState() {
    super.initState();

    final initial = widget.dosen?.toFormFields() ?? <String, String>{};

    const keys = [
      'kode_dosen',
      'nip',
      'nama',
      'tahun_lulus',
      'no_hp',
      'id_jabatan',
      'id_status_prodi',
      'id_status_aktivitas',
      'id_pendidikan',
      'id_agama',
    ];

    for (final key in keys) {
      _controllers[key] = TextEditingController(
        text: initial[key] ?? '',
      );
    }

    final dosen = widget.dosen;

    if (dosen != null) {
      _jabatanFungsional = _validOption(
        dosen.jabatanFungsional,
        _jabatanIds.keys.toList(),
      );

      _statusProdi = _validOption(
        dosen.statusProdi,
        _statusProdiIds.keys.toList(),
      );

      _statusAktivitas = _validOption(
        dosen.statusAktivitas,
        _statusAktivitasIds.keys.toList(),
      );

      _pendidikanTerakhir = _validOption(
        dosen.pendidikanTerakhir,
        _pendidikanIds.keys.toList(),
      );

      _jenisKelamin = _validOption(
        dosen.jenisKelamin,
        const ['Laki-laki', 'Perempuan'],
      );

      _agama = _validOption(
        dosen.agama,
        _agamaIds.keys.toList(),
      );

      // Pastikan ID tetap terisi saat mengedit data.
      _setIdIfEmpty('id_jabatan', _jabatanIds, _jabatanFungsional);
      _setIdIfEmpty('id_status_prodi', _statusProdiIds, _statusProdi);
      _setIdIfEmpty(
        'id_status_aktivitas',
        _statusAktivitasIds,
        _statusAktivitas,
      );
      _setIdIfEmpty('id_pendidikan', _pendidikanIds, _pendidikanTerakhir);
      _setIdIfEmpty('id_agama', _agamaIds, _agama);
    }
  }

  void _setIdIfEmpty(
    String key,
    Map<String, String> mapping,
    String? selected,
  ) {
    if (_controllers[key]!.text.isEmpty && selected != null) {
      _controllers[key]!.text = mapping[selected] ?? '';
    }
  }

  void _selectOption(
    String? value,
    String? Function(String?) update,
    String idField,
    Map<String, String> mapping,
  ) {
    setState(() {
      update(value);

      _controllers[idField]!.text =
          value == null ? '' : mapping[value] ?? '';
    });
  }

  String? _validOption(String value, List<String> options) {
    for (final option in options) {
      if (option.toLowerCase() == value.toLowerCase()) {
        return option;
      }
    }
    return null;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _sectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[keyName],
        enabled: !_saving,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: requiredField ? '$label *' : label,
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF7F9FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: Color(0xFFDCE3ED),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: _blue,
              width: 1.5,
            ),
          ),
        ),
        validator: requiredField
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return '$label wajib diisi';
                }
                return null;
              }
            : null,
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: '$label *',
          filled: true,
          fillColor: const Color(0xFFF7F9FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: Color(0xFFDCE3ED),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: _blue,
              width: 1.5,
            ),
          ),
        ),
        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: _saving ? null : onChanged,
        validator: (selected) {
          return selected == null ? '$label wajib dipilih' : null;
        },
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi ID referensi sebelum dikirim ke API.
    final requiredIds = [
      'id_jabatan',
      'id_status_prodi',
      'id_status_aktivitas',
      'id_pendidikan',
      'id_agama',
    ];

    for (final key in requiredIds) {
      if (_controllers[key]!.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pilihan $key belum memiliki ID.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    }

    setState(() => _saving = true);

    final fields = <String, String>{
      for (final entry in _controllers.entries)
        entry.key: entry.value.text.trim(),

      'jabatan_fungsional': _jabatanFungsional ?? '',
      'status_prodi': _statusProdi ?? '',
      'status_aktivitas': _statusAktivitas ?? '',
      'pendidikan_terakhir': _pendidikanTerakhir ?? '',
      'jenis_kelamin': _jenisKelamin ?? '',
      'agama': _agama ?? '',
    };

    try {
      if (_isEdit) {
        await _api.updateDosen(widget.dosen!.id, fields);
      } else {
        await _api.createDosen(fields);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Data Dosen' : 'Tambah Data Dosen',
        ),
        backgroundColor: const Color(0xFFF5F7FB),
        foregroundColor: _navy,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _card([
              Text(
                _isEdit
                    ? 'Perbarui Informasi Dosen'
                    : 'Formulir Dosen Baru',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Lengkapi informasi dosen. Kolom bertanda bintang wajib diisi.',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),
            ]),
            const SizedBox(height: 16),

            _card([
              _sectionTitle(
                icon: Icons.badge_outlined,
                title: 'Informasi Identitas',
                subtitle: 'Identitas utama dosen',
              ),
              _textField(
                keyName: 'kode_dosen',
                label: 'Kode Dosen',
                hint: 'Contoh: D033',
                requiredField: true,
              ),
              _textField(
                keyName: 'nip',
                label: 'NIP',
                hint: 'Masukkan NIP dosen',
                keyboardType: TextInputType.number,
              ),
              _textField(
                keyName: 'nama',
                label: 'Nama Lengkap dan Gelar',
                hint: 'Masukkan nama lengkap beserta gelar',
                requiredField: true,
              ),
            ]),
            const SizedBox(height: 16),

            _card([
              _sectionTitle(
                icon: Icons.school_outlined,
                title: 'Informasi Akademik dan Kepegawaian',
                subtitle: 'Jabatan, status, dan riwayat pendidikan',
              ),
              _dropdown(
                label: 'Jabatan Fungsional',
                value: _jabatanFungsional,
                options: _jabatanIds.keys.toList(),
                onChanged: (value) => _selectOption(
                  value,
                  (v) => _jabatanFungsional = v,
                  'id_jabatan',
                  _jabatanIds,
                ),
              ),
              _dropdown(
                label: 'Status Prodi',
                value: _statusProdi,
                options: _statusProdiIds.keys.toList(),
                onChanged: (value) => _selectOption(
                  value,
                  (v) => _statusProdi = v,
                  'id_status_prodi',
                  _statusProdiIds,
                ),
              ),
              _dropdown(
                label: 'Status Aktivitas',
                value: _statusAktivitas,
                options: _statusAktivitasIds.keys.toList(),
                onChanged: (value) => _selectOption(
                  value,
                  (v) => _statusAktivitas = v,
                  'id_status_aktivitas',
                  _statusAktivitasIds,
                ),
              ),
              _dropdown(
                label: 'Pendidikan Terakhir',
                value: _pendidikanTerakhir,
                options: _pendidikanIds.keys.toList(),
                onChanged: (value) => _selectOption(
                  value,
                  (v) => _pendidikanTerakhir = v,
                  'id_pendidikan',
                  _pendidikanIds,
                ),
              ),
              _textField(
                keyName: 'tahun_lulus',
                label: 'Tahun Lulus',
                hint: 'Contoh: 2015',
                keyboardType: TextInputType.number,
              ),
            ]),
            const SizedBox(height: 16),

            _card([
              _sectionTitle(
                icon: Icons.person_add_alt_1_outlined,
                title: 'Informasi Pribadi',
                subtitle: 'Informasi tambahan dosen',
              ),
              _dropdown(
                label: 'Jenis Kelamin',
                value: _jenisKelamin,
                options: const ['Laki-laki', 'Perempuan'],
                onChanged: (value) {
                  setState(() => _jenisKelamin = value);
                },
              ),
              _textField(
                keyName: 'no_hp',
                label: 'Nomor HP',
                hint: 'Contoh: 081234567890',
                keyboardType: TextInputType.phone,
              ),
              _dropdown(
                label: 'Agama',
                value: _agama,
                options: _agamaIds.keys.toList(),
                onChanged: (value) => _selectOption(
                  value,
                  (v) => _agama = v,
                  'id_agama',
                  _agamaIds,
                ),
              ),
            ]),
            const SizedBox(height: 16),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      _saving
                          ? 'Menyimpan...'
                          : _isEdit
                              ? 'Simpan Perubahan'
                              : 'Simpan Data Dosen',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Pastikan informasi yang dimasukkan sudah benar sebelum menyimpan data ke dalam sistem.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}