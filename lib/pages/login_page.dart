import 'package:flutter/material.dart';

import '../main.dart';
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  static const String _adminUsername = 'admin';
  static const String _adminPassword = 'Theresia!!!2026';

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AdminDashboard()),
    );
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: kPrimary),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Stack(children: [
        Container(
          height: MediaQuery.of(context).size.height * .48,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF193A9C), Color(0xFF3157D5), Color(0xFF4385F5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(children: [
                  Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white))),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(30, 34, 30, 28),
                    decoration: BoxDecoration(color: const Color(0xFFF8F9FD), borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withAlpha(28), blurRadius: 25, offset: const Offset(0, 10))]),
                    child: Form(
                      key: _formKey,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Center(child: Text('A D M I N I S T R A T O R   A C C E S S', style: TextStyle(color: kPrimary, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5))),
                        const SizedBox(height: 18),
                        const Center(child: CircleAvatar(radius: 34, backgroundColor: kPrimary, child: Icon(Icons.shield_outlined, color: Colors.white, size: 35))),
                        const SizedBox(height: 18),
                        const Center(child: Text('Selamat Datang', style: TextStyle(color: Color(0xFF151D32), fontSize: 25, fontWeight: FontWeight.bold))),
                        const SizedBox(height: 9),
                        const Center(child: Text('Silakan masuk untuk mengelola data dosen', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF71809B), fontSize: 12))),
                        const SizedBox(height: 5),
                        const Center(child: Text('Sistem Informasi Data Dosen TRPL', style: TextStyle(color: Color(0xFF2449C7), fontWeight: FontWeight.bold, fontSize: 12))),
                        const SizedBox(height: 30),
                        const Text('Username Admin', style: TextStyle(color: Color(0xFF344158), fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: _username,
                          textInputAction: TextInputAction.next,
                          decoration: _decoration('Masukkan username admin', Icons.person_outline),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Username wajib diisi';
                            if (value.trim() != _adminUsername) return 'Username salah';
                            return null;
                          },
                        ),
                        const SizedBox(height: 21),
                        const Text('Password', style: TextStyle(color: Color(0xFF344158), fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _login(),
                          decoration: _decoration(
                            'Masukkan password',
                            Icons.lock_outline,
                            suffix: TextButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              child: Text(_obscure ? 'Lihat' : 'Sembunyikan'),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Password wajib diisi';
                            if (value != _adminPassword) return 'Password salah';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity, height: 52,
                          child: FilledButton(
                            onPressed: _login,
                            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2860E8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text('Masuk ke Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
                              SizedBox(width: 10), Icon(Icons.arrow_forward_rounded),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.lock, size: 14, color: Colors.orange), SizedBox(width: 8),
                          Text('Halaman khusus administrator', style: TextStyle(color: Color(0xFF71809B), fontSize: 11)),
                        ])),
                        const SizedBox(height: 22),
                        Row(children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('ATAU', style: TextStyle(color: Color(0xFF9AA5B5), fontSize: 9, fontWeight: FontWeight.bold))),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ]),
                        const SizedBox(height: 14),
                        SizedBox(width: double.infinity, height: 44, child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.home_outlined, size: 16),
                          label: const Text('Kembali ke Halaman Utama'),
                        )),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 10),
                        const Center(child: Text('Sistem Informasi Data Dosen TRPL', style: TextStyle(color: Color(0xFF71809B), fontSize: 10))),
                        const SizedBox(height: 5),
                        const Center(child: Text('© 2026 Kelompok 4', style: TextStyle(color: Color(0xFF8793A8), fontSize: 10))),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
