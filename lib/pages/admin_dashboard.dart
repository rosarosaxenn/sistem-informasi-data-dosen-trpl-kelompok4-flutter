import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../api_config.dart';
import 'dosen_page.dart';
import 'integrasi_page.dart';
import 'landing_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selected = 0;

  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();

  String _method = 'GET';
  String _tab = 'JSON';
  bool _loading = false;
  bool _inFlight = false;
  bool _showApiKey = false;

  int? _statusCode;
  int? _elapsedMilliseconds;
  int? _responseBytes;

  static const String _emptyResponse =
      'Belum ada request. Pilih method dan endpoint, lalu tekan Send.';

  String _rawResponse = _emptyResponse;
  String _responseHeaders = '';
  dynamic _jsonResponse;

  // Auto refresh live
  Timer? _timer;
  bool _autoRefresh = false;
  int _intervalSeconds = 10;

  // Favorit dan riwayat (disimpan di memori selama aplikasi terbuka)
  final List<_Favorite> _favorites = [];
  final List<_HistoryItem> _history = [];

  static const String _matkulEndpoint =
      'https://api-data-dosen-trpl-kelompok-4.hostless.app/matkul_proxy.php?path=matkul';
  static const String _jadwalEndpoint =
      'https://api.jsdwaltrpl.my.id/api/v1/jadwal';
  static const String _dosenK2Endpoint =
      'https://api.jsdwaltrpl.my.id/api/v1/dosen';

  static const Color _background = Color(0xFFF2F5FC);
  static const Color _sidebarColor = Color(0xFF123052);
  static const Color _primaryBlue = Color(0xFF2864E8);
  static const Color _textNavy = Color(0xFF17365D);

  final List<_MenuItem> _menu = const [
    _MenuItem('Dashboard', Icons.home_outlined, 'Ringkasan sistem'),
    _MenuItem('Data Dosen', Icons.people_alt_outlined, 'Kelompok 4'),
    _MenuItem('Mata Kuliah', Icons.menu_book_outlined, 'Kelompok 3'),
    _MenuItem('Jadwal Kuliah', Icons.calendar_month_outlined, 'Kelompok 2'),
    _MenuItem('Integrasi API', Icons.electrical_services_outlined, ''),
  ];

  @override
  void initState() {
    super.initState();
    _urlController.text = ApiConfig.dosenUrl;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _urlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  String get _pageTitle {
    switch (_selected) {
      case 1:
        return 'Data Dosen';
      case 2:
        return 'Mata Kuliah';
      case 3:
        return 'Jadwal Kuliah';
      case 4:
        return 'Integrasi API';
      default:
        return 'Dashboard';
    }
  }

  String _defaultUrlForMenu(int index) {
    if (index == 2) return _matkulEndpoint;
    if (index == 3) return _jadwalEndpoint;
    return ApiConfig.dosenUrl;
  }

  void _selectMenu(int index) {
    _stopAutoRefresh();
    setState(() {
      _selected = index;
      _method = 'GET';
      _statusCode = null;
      _elapsedMilliseconds = null;
      _responseBytes = null;
      _jsonResponse = null;
      _rawResponse = _emptyResponse;
      _urlController.text = _defaultUrlForMenu(index);
    });
  }

  void _setQuickEndpoint(String type) {
    setState(() {
      _method = 'GET';
      switch (type) {
        case 'dosen':
          _urlController.text = ApiConfig.dosenUrl;
          break;
        case 'dosen_nokey':
          _urlController.text = ApiConfig.dosenUrl;
          _apiKeyController.clear();
          break;
        case 'dosen_key':
          _urlController.text = ApiConfig.dosenUrl;
          _apiKeyController.text = ApiConfig.apiKey;
          break;
        case 'matkul':
          _urlController.text = _matkulEndpoint;
          break;
        case 'jadwal':
          _urlController.text = _jadwalEndpoint;
          break;
        default:
          _urlController.text = _dosenK2Endpoint;
      }
    });
  }

  // ---------------------------------------------------------------
  // Aksi: Copy URL, Reset Request, Favorit, Riwayat, Auto Refresh
  // ---------------------------------------------------------------

  Future<void> _copyUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showMessage('Belum ada URL untuk disalin.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: url));
    _showMessage('URL berhasil disalin.');
  }

  void _resetRequest() {
    _stopAutoRefresh();
    setState(() {
      _method = 'GET';
      _urlController.text = _defaultUrlForMenu(_selected);
      _apiKeyController.clear();
      _statusCode = null;
      _elapsedMilliseconds = null;
      _responseBytes = null;
      _jsonResponse = null;
      _rawResponse = _emptyResponse;
      _tab = 'JSON';
    });
  }

  void _addFavorite() {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showMessage('Isi URL endpoint terlebih dahulu.');
      return;
    }
    final exists = _favorites.any((f) => f.method == _method && f.url == url);
    if (exists) {
      _showMessage('Endpoint ini sudah ada di favorit.');
      return;
    }
    setState(() => _favorites.insert(0, _Favorite(_method, url)));
    _showMessage('Ditambahkan ke Endpoint Favorit.');
  }

  void _loadRequest(String method, String url) {
    setState(() {
      _method = method;
      _urlController.text = url;
    });
  }

  void _pushHistory(String method, String url, int? status, int? ms) {
    _history.insert(0, _HistoryItem(method, url, status, ms, DateTime.now()));
    if (_history.length > 30) _history.removeLast();
  }

  void _toggleAutoRefresh(bool value) {
    if (value) {
      setState(() => _autoRefresh = true);
      _restartTimer();
      _sendRequest(silent: true);
    } else {
      _stopAutoRefresh();
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    if (!_autoRefresh) return;
    _timer = Timer.periodic(Duration(seconds: _intervalSeconds), (_) {
      if (mounted) _sendRequest(silent: true);
    });
  }

  void _stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
    if (_autoRefresh && mounted) {
      setState(() => _autoRefresh = false);
    } else {
      _autoRefresh = false;
    }
  }

  // ---------------------------------------------------------------
  // Request
  // ---------------------------------------------------------------

  Map<String, String> _requestHeaders(Uri uri) {
    final headers = <String, String>{'Accept': 'application/json'};

    // API key Kelompok 4 hanya dikirim ke server Kelompok 4,
    // supaya tidak terkirim ke API kelompok lain.
    final key = _apiKeyController.text.trim();
    final ownServer = uri.host == Uri.parse(ApiConfig.baseUrl).host;
    if (key.isNotEmpty && ownServer) {
      headers[ApiConfig.apiKeyHeader] = key;
    }

    return headers;
  }

  Future<void> _sendRequest({bool silent = false}) async {
    if (_inFlight) return;

    final endpoint = _urlController.text.trim();
    final uri = Uri.tryParse(endpoint);

    if (endpoint.isEmpty || uri == null || !uri.hasScheme || !uri.hasAuthority) {
      if (silent) {
        _stopAutoRefresh();
      }
      _showMessage(endpoint.isEmpty
          ? 'Masukkan URL endpoint API terlebih dahulu.'
          : 'URL endpoint tidak valid.');
      return;
    }

    _inFlight = true;
    final method = _method;

    setState(() {
      _loading = true;
      if (!silent) {
        _statusCode = null;
        _elapsedMilliseconds = null;
        _responseBytes = null;
        _responseHeaders = '';
        _jsonResponse = null;
        _rawResponse = 'Mengirim request...';
      }
    });

    final stopwatch = Stopwatch()..start();
    const timeout = Duration(seconds: 45);

    try {
      final headers = _requestHeaders(uri);
      late http.Response response;

      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(timeout);
          break;
        case 'POST':
          response = await http.post(uri, headers: headers).timeout(timeout);
          break;
        case 'PUT':
          response = await http.put(uri, headers: headers).timeout(timeout);
          break;
        case 'PATCH':
          response = await http.patch(uri, headers: headers).timeout(timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(timeout);
          break;
        case 'HEAD':
          response = await http.head(uri, headers: headers).timeout(timeout);
          break;
        case 'OPTIONS':
          final request = http.Request('OPTIONS', uri)..headers.addAll(headers);
          final client = http.Client();
          try {
            final streamedResponse = await client.send(request).timeout(timeout);
            response = await http.Response.fromStream(streamedResponse);
          } finally {
            client.close();
          }
          break;
        default:
          throw Exception('HTTP method tidak didukung.');
      }

      stopwatch.stop();

      final responseText = utf8.decode(response.bodyBytes);
      final responseHeadersText = response.headers.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
      final rawResponseText = [
        'HTTP ${response.statusCode}',
        if (responseHeadersText.isNotEmpty) responseHeadersText,
        '',
        responseText.isEmpty ? '(Response body kosong)' : responseText,
      ].join('\n');
      dynamic decoded;

      try {
        decoded = jsonDecode(responseText);
      } catch (_) {
        decoded = null;
      }

      if (!mounted) return;

      setState(() {
        _statusCode = response.statusCode;
        _elapsedMilliseconds = stopwatch.elapsedMilliseconds;
        _responseBytes = response.bodyBytes.length;
        _responseHeaders = responseHeadersText;
        _rawResponse = rawResponseText;
        _jsonResponse = decoded;
        if (!silent) {
          _tab = 'JSON';
          _pushHistory(method, endpoint, response.statusCode,
              stopwatch.elapsedMilliseconds);
        }
      });
    } catch (error) {
      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        _elapsedMilliseconds = stopwatch.elapsedMilliseconds;
        _rawResponse = 'Request gagal: $error';
        if (!silent) {
          _pushHistory(method, endpoint, null, stopwatch.elapsedMilliseconds);
        }
      });
    } finally {
      _inFlight = false;
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _logout() {
    _timer?.cancel();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LandingPage()),
          (route) => false,
    );
  }

  // ---------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------

  Widget _sidebar({required bool compact}) {
    return Container(
      width: 227,
      color: _sidebarColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 27, 15, 34),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 21,
                  backgroundColor: _primaryBlue,
                  child: Icon(Icons.school, color: Colors.white),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Dosen',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'TRPL Information System',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 15, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MENU UTAMA',
                style: TextStyle(
                  color: Color(0xFF9DB9D8),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          for (int i = 0; i < _menu.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: InkWell(
                onTap: () {
                  _selectMenu(i);
                  if (compact) Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: _selected == i ? _primaryBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(_menu[i].icon, color: Colors.white, size: 19),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _menu[i].title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_menu[i].subtitle.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  _menu[i].subtitle,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          const Divider(color: Colors.white24, indent: 16, endIndent: 16),
          const Padding(
            padding: EdgeInsets.fromLTRB(23, 13, 15, 25),
            child: Row(
              children: [
                Icon(Icons.code, color: Colors.white70, size: 19),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelompok 4',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Teknologi Rekayasa\nPerangkat Lunak',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Container(
      height: 62,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          if (MediaQuery.of(context).size.width < 900)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            )
          else
            const Icon(Icons.menu, color: _textNavy),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Color(0xFFE6EDFF),
                  child: Icon(Icons.person, size: 16, color: _textNavy),
                ),
                SizedBox(width: 9),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Administrator',
                      style: TextStyle(
                        color: _textNavy,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      'Pengelola Sistem',
                      style: TextStyle(color: Colors.blueGrey, fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: _textNavy),
          ),
        ],
      ),
    );
  }

  Widget _pageHeading() {
    final groupDescription = _selected == 2
        ? 'API Kelompok 3 • Data Mata Kuliah'
        : _selected == 3
        ? 'API Kelompok 2 • Jadwal Perkuliahan'
        : _selected == 1
        ? 'API Kelompok 4 • Data Dosen'
        : 'TRPL Information System';

    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 17, 25, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _pageTitle,
            style: const TextStyle(
              color: _textNavy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            groupDescription,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              const Icon(Icons.electrical_services, color: _textNavy, size: 25),
              const SizedBox(width: 10),
              Text(
                _pageTitle,
                style: const TextStyle(
                  color: _textNavy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            _selected == 2
                ? 'Halaman pengujian API Mata Kuliah Kelompok 3.'
                : _selected == 3
                ? 'Halaman pengujian API Jadwal Kuliah Kelompok 2.'
                : 'Halaman pengujian API Data Dosen Kelompok 4.',
            style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: _textNavy.withAlpha(10),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Kotak bergaris untuk bagian di dalam panel (API Key, Auto Refresh,
  /// Favorit, Riwayat).
  Widget _section({
    required IconData icon,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FD),
        border: Border.all(color: const Color(0xFFDCE6F8)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _textNavy, size: 15),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _textNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 9),
          child,
        ],
      ),
    );
  }

  Widget _smallAction(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 15),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _textNavy,
        side: const BorderSide(color: Color(0xFFDCE6F8)),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        minimumSize: const Size(0, 36),
      ),
    );
  }

  Widget _apiKeySection() {
    return _section(
      icon: Icons.lock,
      title: 'API Key Kelompok 4',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _apiKeyController,
            enabled: !_loading,
            obscureText: !_showApiKey,
            decoration: InputDecoration(
              hintText: 'Masukkan API Key...',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              fillColor: Colors.white,
              filled: true,
              suffixIcon: IconButton(
                tooltip: _showApiKey ? 'Sembunyikan' : 'Tampilkan',
                onPressed: () => setState(() => _showApiKey = !_showApiKey),
                icon: Icon(
                  _showApiKey ? Icons.visibility_off : Icons.visibility,
                  color: Colors.blueGrey,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Kosongkan untuk akses publik terbatas. API Key yang benar diperlukan sesuai aturan autentikasi endpoint.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _autoRefreshSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FD),
        border: Border.all(color: const Color(0xFFDCE6F8)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 0,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value: _autoRefresh,
                onChanged: (value) => _toggleAutoRefresh(value ?? false),
              ),
              const Text(
                'Auto Refresh Live',
                style: TextStyle(
                  color: _textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Interval:',
                style: TextStyle(
                  color: _textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _intervalSeconds,
                underline: const SizedBox.shrink(),
                style: const TextStyle(color: _textNavy, fontSize: 12),
                items: const [5, 10, 30, 60]
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text('$s detik')),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() => _intervalSeconds = value ?? 10);
                  _restartTimer();
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _autoRefresh ? Colors.green : Colors.blueGrey.shade200,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _autoRefresh
                    ? 'Live aktif • tiap $_intervalSeconds detik'
                    : 'Live tidak aktif',
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _favoritesSection() {
    return _section(
      icon: Icons.star,
      title: 'Endpoint Favorit',
      child: _favorites.isEmpty
          ? const Text(
        'Belum ada favorit.',
        style: TextStyle(color: Colors.blueGrey, fontSize: 11),
      )
          : Column(
        children: [
          for (final favorite in _favorites)
            InkWell(
              onTap: () => _loadRequest(favorite.method, favorite.url),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    _methodBadge(favorite.method),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        favorite.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textNavy,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus favorit',
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          setState(() => _favorites.remove(favorite)),
                      icon: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _methodBadge(String method) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EDFF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        method,
        style: const TextStyle(
          color: _primaryBlue,
          fontWeight: FontWeight.bold,
          fontSize: 9,
        ),
      ),
    );
  }

  String _clock(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }

  Widget _historySection() {
    return _section(
      icon: Icons.history,
      title: 'Request History',
      trailing: _history.isEmpty
          ? null
          : TextButton(
        onPressed: () => setState(_history.clear),
        style: TextButton.styleFrom(
          foregroundColor: Colors.red,
          textStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        child: const Text('Hapus History'),
      ),
      child: _history.isEmpty
          ? const Text(
        'Belum ada riwayat request.',
        style: TextStyle(color: Colors.blueGrey, fontSize: 11),
      )
          : Column(
        children: [
          for (final item in _history.take(15))
            InkWell(
              onTap: () => _loadRequest(item.method, item.url),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    _methodBadge(item.method),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textNavy,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${_clock(item.time)}'
                                '${item.ms != null ? ' • ${item.ms} ms' : ''}',
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.status?.toString() ?? 'Gagal',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: item.status != null &&
                            item.status! >= 200 &&
                            item.status! < 300
                            ? Colors.green.shade700
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _apiRequestPanel() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFEAF0FF),
                child: Icon(Icons.send, color: _primaryBlue, size: 19),
              ),
              SizedBox(width: 11),
              Text(
                'API Request',
                style: TextStyle(
                  color: _textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final methodDropdown = DropdownButtonFormField<String>(
                // key: supaya dropdown ikut berubah saat method diubah dari kode
                // (misalnya lewat Endpoint Cepat atau Riwayat).
                key: ValueKey(_method),
                initialValue: _method,
                isExpanded: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 13,
                  ),
                ),
                items: const [
                  'GET',
                  'POST',
                  'PUT',
                  'PATCH',
                  'DELETE',
                  'HEAD',
                  'OPTIONS',
                ]
                    .map(
                      (method) => DropdownMenuItem(
                    value: method,
                    child: Text(method),
                  ),
                )
                    .toList(),
                onChanged: _loading
                    ? null
                    : (value) => setState(() => _method = value ?? 'GET'),
              );

              final urlField = TextField(
                controller: _urlController,
                enabled: !_loading,
                decoration: const InputDecoration(
                  hintText: 'Masukkan URL endpoint API...',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 14,
                  ),
                ),
              );

              final sendButton = FilledButton.icon(
                onPressed: _loading ? null : () => _sendRequest(),
                icon: _loading
                    ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.send, size: 17),
                label: const Text('Send'),
                style: FilledButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  minimumSize: const Size(95, 49),
                ),
              );

              if (constraints.maxWidth < 650) {
                return Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 105, child: methodDropdown),
                        const SizedBox(width: 9),
                        Expanded(child: urlField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(width: double.infinity, child: sendButton),
                  ],
                );
              }

              return Row(
                children: [
                  SizedBox(width: 125, child: methodDropdown),
                  const SizedBox(width: 10),
                  Expanded(child: urlField),
                  const SizedBox(width: 10),
                  sendButton,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _smallAction(Icons.copy, 'Copy URL', _copyUrl),
              _smallAction(Icons.refresh, 'Reset Request', _resetRequest),
              _smallAction(Icons.star_border, 'Tambah Favorit', _addFavorite),
            ],
          ),
          const SizedBox(height: 16),
          _apiKeySection(),
          const SizedBox(height: 17),
          const Text(
            'ENDPOINT CEPAT',
            style: TextStyle(
              color: Colors.blueGrey,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 9,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.people, size: 16, color: _primaryBlue),
                label: const Text('GET Dosen • Kelompok 4'),
                onPressed: () => _setQuickEndpoint('dosen'),
              ),
              ActionChip(
                avatar: const Icon(Icons.lock_open, size: 16, color: Colors.orange),
                label: const Text('GET Dosen • Tanpa API Key'),
                onPressed: () => _setQuickEndpoint('dosen_nokey'),
              ),
              ActionChip(
                avatar: const Icon(Icons.lock, size: 16, color: Colors.orange),
                label: const Text('GET Dosen • Dengan API Key'),
                onPressed: () => _setQuickEndpoint('dosen_key'),
              ),
              ActionChip(
                avatar: const Icon(Icons.menu_book, size: 16, color: _primaryBlue),
                label: const Text('GET Mata Kuliah • Kelompok 3'),
                onPressed: () => _setQuickEndpoint('matkul'),
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_month, size: 16, color: _primaryBlue),
                label: const Text('GET Jadwal • Kelompok 2'),
                onPressed: () => _setQuickEndpoint('jadwal'),
              ),
              ActionChip(
                avatar: const Icon(Icons.groups, size: 16, color: _primaryBlue),
                label: const Text('GET Dosen • Kelompok 2'),
                onPressed: () => _setQuickEndpoint('dosen_k2'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _autoRefreshSection(),
          const SizedBox(height: 14),
          _favoritesSection(),
          const SizedBox(height: 14),
          _historySection(),
        ],
      ),
    );
  }

  /// Mencari daftar objek (List of Map) di dalam response, termasuk yang
  /// bersarang, misalnya {"data": [...]} atau {"data": {"items": [...]}}.
  List<Map<String, dynamic>>? _findRows(dynamic value, int depth) {
    if (value is List) {
      final maps = value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      if (maps.isNotEmpty) return maps;
      return null;
    }

    if (value is Map && depth < 3) {
      for (final nested in value.values) {
        final rows = _findRows(nested, depth + 1);
        if (rows != null) return rows;
      }
    }

    return null;
  }

  List<Map<String, dynamic>> _extractRows(dynamic value) {
    if (value == null) return [];

    final found = _findRows(value, 0);
    if (found != null) return found;

    if (value is Map) return [Map<String, dynamic>.from(value)];

    return [];
  }

  Widget _tableResponse() {
    final rows = _extractRows(_jsonResponse);

    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Response belum berisi data berbentuk tabel.',
            style: TextStyle(color: Colors.blueGrey),
          ),
        ),
      );
    }

    final columns = <String>[];
    for (final row in rows) {
      for (final key in row.keys) {
        if (!columns.contains(key)) columns.add(key);
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: columns
            .map(
              (column) => DataColumn(
            label: Text(
              column,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        )
            .toList(),
        rows: rows.map((row) {
          return DataRow(
            cells: columns
                .map(
                  (column) => DataCell(
                Text(
                  (row[column] ?? '').toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
                .toList(),
          );
        }).toList(),
      ),
    );
  }

  Widget _responseContent() {
    if (_tab == 'Tabel') return _tableResponse();

    if (_tab == 'JSON' && _jsonResponse != null) {
      return SelectableText(
        const JsonEncoder.withIndent('  ').convert(_jsonResponse),
        style: const TextStyle(
          color: Color(0xFFE7F1FF),
          fontFamily: 'monospace',
          fontSize: 11,
          height: 1.6,
        ),
      );
    }

    return SelectableText(
      _rawResponse.isEmpty ? '(Response kosong)' : _rawResponse,
      style: const TextStyle(
        color: Color(0xFFE7F1FF),
        fontFamily: 'monospace',
        fontSize: 11,
        height: 1.6,
      ),
    );
  }

  Widget _responsePanel() {
    final success =
        _statusCode != null && _statusCode! >= 200 && _statusCode! < 300;

    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFEAF0FF),
                child: Icon(Icons.data_object, color: _primaryBlue, size: 19),
              ),
              const SizedBox(width: 11),
              const Text(
                'Response',
                style: TextStyle(
                  color: _textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              if (_statusCode != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: success
                        ? const Color(0xFFDDF7E8)
                        : const Color(0xFFFFE5E5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$_statusCode',
                    style: TextStyle(
                      color: success ? Colors.green.shade800 : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                )
              else
                const Text(
                  'Belum ada request',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 10),
                ),
              const SizedBox(width: 10),
              if (_elapsedMilliseconds != null)
                Text(
                  'Waktu: $_elapsedMilliseconds ms',
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 10),
                ),
              if (_responseBytes != null)
                Padding(
                  padding: const EdgeInsets.only(left: 9),
                  child: Text(
                    'Ukuran: $_responseBytes bytes',
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 5,
            children: [
              for (final tab in ['JSON', 'Tabel', 'Raw'])
                TextButton(
                  onPressed: () => setState(() => _tab = tab),
                  style: TextButton.styleFrom(
                    backgroundColor:
                    _tab == tab ? _primaryBlue : const Color(0xFFF0F4FC),
                    foregroundColor: _tab == tab ? Colors.white : _textNavy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                  ),
                  child: Text(tab),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 220,
              maxHeight: 430,
            ),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              // Tab Tabel memakai latar putih supaya tulisan tabel terbaca.
              color: _tab == 'Tabel' ? Colors.white : const Color(0xFF17263C),
              border: _tab == 'Tabel'
                  ? Border.all(color: const Color(0xFFDCE6F8))
                  : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SingleChildScrollView(
              child: _tab == 'Tabel'
                  ? DefaultTextStyle(
                style: const TextStyle(color: _textNavy),
                child: _tableResponse(),
              )
                  : _responseContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _apiExplorerPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pageHeading(),
        Padding(
          padding: const EdgeInsets.fromLTRB(25, 0, 25, 28),
          child: Column(
            children: [
              _apiRequestPanel(),
              const SizedBox(height: 18),
              _responsePanel(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dashboardPage() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _pageHeading(),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 0, 25, 25),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth > 700
                    ? (constraints.maxWidth - 18) / 2
                    : constraints.maxWidth;

                final items = [
                  (
                  'Data Dosen',
                  'Kelola direktori dosen TRPL',
                  Icons.people_alt_outlined,
                  1,
                  ),
                  (
                  'Mata Kuliah',
                  'Lihat dan uji data mata kuliah',
                  Icons.menu_book_outlined,
                  2,
                  ),
                  (
                  'Jadwal Kuliah',
                  'Lihat dan uji jadwal perkuliahan',
                  Icons.calendar_month_outlined,
                  3,
                  ),
                  (
                  'Integrasi API',
                  'Monitoring dan pencocokan data API',
                  Icons.electrical_services_outlined,
                  4,
                  ),
                ];

                return Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  children: items.map((item) {
                    return SizedBox(
                      width: width,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => _selectMenu(item.$4),
                        child: _panel(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 27,
                                backgroundColor: const Color(0xFFEAF0FF),
                                child: Icon(item.$3, color: _primaryBlue),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$1,
                                      style: const TextStyle(
                                        color: _textNavy,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        color: Colors.blueGrey,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: _primaryBlue,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;

    Widget page;
    if (_selected == 0) {
      page = _dashboardPage();
    } else if (_selected == 1) {
      page = const DosenPage();
    } else if (_selected == 4) {
      // Halaman Integrasi API mengatur scroll-nya sendiri (CustomScrollView).
      page = const IntegrasiPage();
    } else {
      page = _apiExplorerPage();
    }

    return Scaffold(
      backgroundColor: _background,
      drawer: wide ? null : Drawer(child: _sidebar(compact: true)),
      body: Row(
        children: [
          if (wide) _sidebar(compact: false),
          Expanded(
            child: Column(
              children: [
                _topBar(),
                Expanded(
                  child: (_selected == 1 || _selected == 4)
                      ? page
                      : SingleChildScrollView(child: page),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final String subtitle;

  const _MenuItem(this.title, this.icon, this.subtitle);
}

class _Favorite {
  final String method;
  final String url;

  const _Favorite(this.method, this.url);
}

class _HistoryItem {
  final String method;
  final String url;
  final int? status;
  final int? ms;
  final DateTime time;

  const _HistoryItem(this.method, this.url, this.status, this.ms, this.time);
}