import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Model dosen mengikuti nama field dari API Kelompok 4.
class Dosen {
  final String id;
  final String kode;
  final String nama;
  final String nip;
  final String jabatanFungsional;
  final String statusProdi;
  final String pendidikanTerakhir;
  final String statusAktivitas;
  final String tahunLulus;
  final String jenisKelamin;
  final String noHp;
  final String agama;
  final String idJabatan;
  final String idStatusProdi;
  final String idStatusAktivitas;
  final String idPendidikan;
  final String idAgama;

  const Dosen({
    required this.id,
    required this.kode,
    required this.nama,
    this.nip = '',
    this.jabatanFungsional = '',
    this.statusProdi = '',
    this.pendidikanTerakhir = '',
    this.statusAktivitas = '',
    this.tahunLulus = '',
    this.jenisKelamin = '',
    this.noHp = '',
    this.agama = '',
    this.idJabatan = '',
    this.idStatusProdi = '',
    this.idStatusAktivitas = '',
    this.idPendidikan = '',
    this.idAgama = '',
  });

  static String _value(dynamic value) => value == null ? '' : value.toString();

  factory Dosen.fromJson(Map<String, dynamic> json) => Dosen(
    id: _value(json['id_dosen']),
    kode: _value(json['kode_dosen']),
    nama: _value(json['nama']).isEmpty
        ? 'Nama tidak tersedia'
        : _value(json['nama']),
    nip: _value(json['nip']),
    jabatanFungsional: _value(json['jabatan_fungsional']),
    statusProdi: _value(json['status_prodi']),
    pendidikanTerakhir: _value(json['pendidikan_terakhir']),
    statusAktivitas: _value(json['status_aktivitas']),
    tahunLulus: _value(json['tahun_lulus']),
    jenisKelamin: _value(json['jenis_kelamin']),
    noHp: _value(json['no_hp']),
    agama: _value(json['agama']),
    idJabatan: _value(json['id_jabatan']),
    idStatusProdi: _value(json['id_status_prodi']),
    idStatusAktivitas: _value(json['id_status_aktivitas']),
    idPendidikan: _value(json['id_pendidikan']),
    idAgama: _value(json['id_agama']),
  );

  Map<String, String> toFormFields() => {
    'kode_dosen': kode,
    'nip': nip,
    'nama': nama,
    'tahun_lulus': tahunLulus,
    'jenis_kelamin': jenisKelamin,
    'no_hp': noHp,
    'id_jabatan': idJabatan,
    'id_status_prodi': idStatusProdi,
    'id_status_aktivitas': idStatusAktivitas,
    'id_pendidikan': idPendidikan,
    'id_agama': idAgama,
  };
}

class DosenApi {
  static const String baseUrl =
      'https://api-data-dosen-trpl-kelompok-4.hostless.app';
  static const String dosenEndpoint = '$baseUrl/api/dosen';
  static const Duration timeout = Duration(seconds: 45);

  /// Samakan persis dengan API_ADMIN_KEY di .env
  static const String apiKey = '';

  static const Map<String, String> headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-API-KEY': apiKey,
  };

  /// Membersihkan payload: string kosong diubah ke null dan ID/tahun dikonversi ke int
  Map<String, dynamic> _cleanPayload(Map<String, String> fields) {
    final Map<String, dynamic> payload = {};
    fields.forEach((key, value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        payload[key] = null;
      } else if (key.startsWith('id_') || key == 'tahun_lulus') {
        payload[key] = int.tryParse(trimmed) ?? trimmed;
      } else {
        payload[key] = trimmed;
      }
    });
    return payload;
  }

  Future<List<Dosen>> getDosen() async {
    final response = await _guard(
      () =>
          http.get(Uri.parse(dosenEndpoint), headers: headers).timeout(timeout),
    );
    _check(response, 'mengambil data dosen');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    dynamic data = decoded;
    if (decoded is Map) {
      data = decoded['data'] ?? decoded['dosen'] ?? decoded['result'];
    }
    if (data is Map) {
      data = data['data'] ?? data['dosen'];
    }
    if (data is! List) {
      throw ApiException(
        'Format response daftar dosen tidak sesuai. Periksa endpoint GET /api/dosen.',
      );
    }
    return data
        .whereType()
        .map((item) => Dosen.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> createDosen(Map<String, String> fields) async {
    final response = await _guard(
      () => http
          .post(
            Uri.parse(dosenEndpoint),
            headers: headers,
            body: jsonEncode(_cleanPayload(fields)),
          )
          .timeout(timeout),
    );
    _check(response, 'menambahkan dosen');
  }

  Future<void> updateDosen(String id, Map<String, String> fields) async {
    final response = await _guard(
      () => http
          .put(
            Uri.parse('$dosenEndpoint/${Uri.encodeComponent(id)}'),
            headers: headers,
            body: jsonEncode(_cleanPayload(fields)),
          )
          .timeout(timeout),
    );
    _check(response, 'memperbarui dosen');
  }

  Future<void> deleteDosen(String id) async {
    final response = await _guard(
      () => http
          .delete(
            Uri.parse('$dosenEndpoint/${Uri.encodeComponent(id)}'),
            headers: headers,
          )
          .timeout(timeout),
    );
    _check(response, 'menghapus dosen');
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw ApiException(
        'Koneksi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } on SocketException {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } on http.ClientException {
      throw ApiException('Koneksi ke server terputus.');
    } on FormatException {
      throw ApiException('Response server bukan JSON yang valid.');
    }
  }

  void _check(http.Response response, String action) {
    String message = '';
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map) {
        if (body['message'] != null) {
          message = body['message'].toString();
        }
        if (body['errors'] != null && body['errors'].toString().isNotEmpty) {
          message += '\nDetail: ${body['errors']}';
        }
        if (body['status'] == false) {
          throw ApiException(
            message.isEmpty ? 'Server menolak permintaan.' : message,
          );
        }
      }
    } catch (error) {
      if (error is ApiException) rethrow;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final detail = message.isEmpty ? '' : '\n$message';
    throw ApiException('Gagal $action. HTTP ${response.statusCode}.$detail');
  }
}

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}