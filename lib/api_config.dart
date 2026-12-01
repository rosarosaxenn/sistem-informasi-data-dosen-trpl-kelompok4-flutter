class ApiConfig {
  static const String baseUrl =
      'https://api-data-dosen-trpl-kelompok-4.hostless.app';

  static const String dosenUrl = '$baseUrl/api/dosen';

  // ---------------------------------------------------------
  // API KEY (dikirim lewat header, sama seperti di Postman)
  // ---------------------------------------------------------
  static const String apiKeyHeader = 'X-API-Key';
  static const String apiKey = '';

  // ---------------------------------------------------------
  // ENDPOINT CRUD
  // Sesuaikan jika temanmu memakai URL yang berbeda.
  // ---------------------------------------------------------
  static String detailUrl(String id) => '$dosenUrl/$id';
  static String updateUrl(String id) => '$dosenUrl/$id';
  static String deleteUrl(String id) => '$dosenUrl/$id';

  // Beberapa API PHP tidak membaca body pada method PUT.
  // Jika UPDATE gagal, ubah menjadi true agar aplikasi mengirim
  // POST dengan tambahan field "_method" = "PUT".
  static const bool updateViaPostOverride = false;

  static Map<String, String> get headers => {
    'Accept': 'application/json',
    'Accept-Encoding': 'identity',
    'User-Agent': 'Flutter-Data-Dosen-TRPL',
    apiKeyHeader: apiKey,
  };
}