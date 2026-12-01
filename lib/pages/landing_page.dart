
import 'package:flutter/material.dart';

import '../main.dart';
import 'login_page.dart';
import 'jelajahi_data_dosen.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  void _login(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  }

  void _openDosen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const JelajahiDataDosenPage(),
      ),
    );
  }

  void _scrollTo(BuildContext context, GlobalKey key) {
    final target = key.currentContext;

    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
        alignment: 0.04,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeKey = GlobalKey();
    final aboutKey = GlobalKey();
    final historyKey = GlobalKey();
    final skillKey = GlobalKey();
    final dataKey = GlobalKey();

    Widget nav(String title, GlobalKey key) => TextButton(
          onPressed: () => _scrollTo(context, key),
          child: Text(
            title,
            style: const TextStyle(
              color: kNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

    Widget heading(
      String label,
      String title,
      String description,
    ) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: kPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: kNavy,
                fontWeight: FontWeight.bold,
                fontSize: 27,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                color: Color(0xFF64748B),
                height: 1.8,
                fontSize: 14,
              ),
            ),
          ],
        );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // NAVBAR
              Container(
                key: homeKey,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 850;

                    final brand = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF193A9C),
                                kPrimary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'T',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TRPL POLMED',
                              style: TextStyle(
                                color: kNavy,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Data Dosen & Informasi Prodi',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );

                    final login = FilledButton(
                      onPressed: () => _login(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF245CE5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                      ),
                      child: const Text(
                        'Login Admin ↗',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );

                    if (wide) {
                      return Row(
                        children: [
                          brand,
                          const Spacer(),
                          nav('Beranda', homeKey),
                          nav('Tentang Prodi', aboutKey),
                          nav('Sejarah', historyKey),
                          nav('Kompetensi', skillKey),
                          nav('Data Dosen', dataKey),
                          const SizedBox(width: 8),
                          login,
                        ],
                      );
                    }

                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: brand),
                            login,
                          ],
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              nav('Beranda', homeKey),
                              nav('Tentang Prodi', aboutKey),
                              nav('Sejarah', historyKey),
                              nav('Kompetensi', skillKey),
                              nav('Data Dosen', dataKey),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // HERO SECTION
              Container(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  55,
                  24,
                  58,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFF7FAFF),
                      Color(0xFFE7F0FF),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 700;

                    final intro = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE9FF),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            '●  POLITEKNIK NEGERI MEDAN',
                            style: TextStyle(
                              color: kPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        const Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: kNavy,
                              fontSize: 38,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                            ),
                            children: [
                              TextSpan(
                                text: 'Mengenal Lebih\nDekat ',
                              ),
                              TextSpan(
                                text: 'TRPL Polmed.',
                                style: TextStyle(
                                  color: Color(0xFF2861E8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Selamat datang di Sistem Informasi Data Dosen Program Studi Teknologi Rekayasa Perangkat Lunak Politeknik Negeri Medan. Temukan informasi program studi dan direktori dosen dalam satu platform.',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            height: 1.8,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openDosen(context),
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text(
                                'Jelajahi Data Dosen',
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () =>
                                  _scrollTo(context, aboutKey),
                              child: const Text(
                                'Tentang Program Studi',
                              ),
                            ),
                          ],
                        ),
                      ],
                    );

                    final visual = Container(
                      constraints: const BoxConstraints(
                        minHeight: 310,
                      ),
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF142B53),
                            Color(0xFF214B91),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(27),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF183A78)
                                .withAlpha(35),
                            blurRadius: 25,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                Icons.code_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                              Icon(
                                Icons.laptop_mac_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ],
                          ),
                          SizedBox(height: 30),
                          Text(
                            'PROGRAM STUDI SARJANA TERAPAN',
                            style: TextStyle(
                              color: Color(0xFFB9D2FF),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'Software\nEngineering',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              height: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Teknologi Rekayasa Perangkat Lunak\nJurusan Teknik Komputer dan Informatika',
                            style: TextStyle(
                              color: Color(0xFFD7E5FF),
                              fontSize: 12,
                              height: 1.8,
                            ),
                          ),
                          Divider(color: Colors.white24),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Politeknik Negeri Medan',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                'D4 TRPL',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );

                    if (wide) {
                      return Row(
                        children: [
                          Expanded(
                            flex: 6,
                            child: intro,
                          ),
                          const SizedBox(width: 35),
                          Expanded(
                            flex: 5,
                            child: visual,
                          ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        intro,
                        const SizedBox(height: 30),
                        visual,
                      ],
                    );
                  },
                ),
              ),

              // STATISTIK
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(
                  22,
                  0,
                  22,
                  42,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: kNavy.withAlpha(18),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    runSpacing: 25,
                    children: [
                      _Stat(
                        value: 'D4',
                        label: 'Jenjang Sarjana Terapan',
                      ),
                      _Stat(
                        value: 'TRPL',
                        label: 'Teknologi Rekayasa Perangkat Lunak',
                      ),
                      _Stat(
                        value: 'POLMED',
                        label: 'Politeknik Negeri Medan',
                      ),
                    ],
                  ),
                ),
              ),

              // TENTANG PROGRAM STUDI
              Container(
                key: aboutKey,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(
                  24,
                  55,
                  24,
                  55,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final text = heading(
                      'Tentang Program Studi',
                      'Membangun Kompetensi di Bidang Rekayasa Perangkat Lunak',
                      'Program Studi Teknologi Rekayasa Perangkat Lunak (TRPL) merupakan program pendidikan Sarjana Terapan (Diploma IV) di Politeknik Negeri Medan yang berada di bawah naungan Jurusan Teknik Komputer dan Informatika. Program studi ini berfokus pada analisis kebutuhan, perancangan sistem, pengembangan aplikasi, pengujian kualitas, hingga pemeliharaan perangkat lunak.',
                    );

                    final info = Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: const [
                        _InfoChip(
                          icon: Icons.school_outlined,
                          title: 'Jenjang',
                          value: 'Diploma IV (D4)',
                        ),
                        _InfoChip(
                          icon: Icons.computer,
                          title: 'Bidang',
                          value: 'Software Engineering',
                        ),
                        _InfoChip(
                          icon: Icons.account_tree,
                          title: 'Jurusan',
                          value: 'Teknik Komputer dan Informatika',
                        ),
                      ],
                    );

                    if (constraints.maxWidth > 700) {
                      return Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 260,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF1FF),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.code,
                                color: kPrimary,
                                size: 90,
                              ),
                            ),
                          ),
                          const SizedBox(width: 35),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                text,
                                const SizedBox(height: 22),
                                info,
                              ],
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        text,
                        const SizedBox(height: 22),
                        info,
                      ],
                    );
                  },
                ),
              ),

              // SEJARAH
              Container(
                key: historyKey,
                color: const Color(0xFFF6F8FD),
                padding: const EdgeInsets.fromLTRB(
                  24,
                  55,
                  24,
                  55,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading(
                      'Sejarah Program Studi',
                      'Perjalanan TRPL Politeknik Negeri Medan',
                      'Mengenal perkembangan Program Studi Teknologi Rekayasa Perangkat Lunak di Politeknik Negeri Medan.',
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: kNavy.withAlpha(12),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: const Row(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: kPrimary,
                            child: Text(
                              'TRPL',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 23,
                              ),
                            ),
                          ),
                          SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              'Program Studi Teknologi Rekayasa Perangkat Lunak merupakan bagian dari pengembangan pendidikan vokasi di bidang teknologi informasi. Program studi ini berfokus pada pengembangan kompetensi analisis, perancangan, pembangunan, pengujian, dan pemeliharaan perangkat lunak.',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                height: 1.8,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // KOMPETENSI
              Container(
                key: skillKey,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(
                  24,
                  55,
                  24,
                  55,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading(
                      'Bidang Keahlian',
                      'Mengenal Dunia Rekayasa Perangkat Lunak',
                      'Rekayasa perangkat lunak mencakup berbagai tahapan dan bidang keahlian dalam membangun solusi digital yang berkualitas.',
                    ),
                    const SizedBox(height: 28),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final count = constraints.maxWidth > 850
                            ? 3
                            : constraints.maxWidth > 550
                                ? 2
                                : 1;

                        const items = [
                          (
                            'Analisis Kebutuhan',
                            'Mengidentifikasi kebutuhan pengguna dan spesifikasi sistem.',
                            Icons.search,
                          ),
                          (
                            'Perancangan Sistem',
                            'Menyusun arsitektur, desain, alur proses, dan antarmuka.',
                            Icons.account_tree,
                          ),
                          (
                            'Pengembangan Aplikasi',
                            'Membangun aplikasi berbasis web, mobile, dan sistem lainnya.',
                            Icons.keyboard,
                          ),
                          (
                            'Pengujian Perangkat Lunak',
                            'Memastikan fungsi dan kualitas perangkat lunak.',
                            Icons.check_circle_outline,
                          ),
                          (
                            'Manajemen Basis Data',
                            'Mengelola penyimpanan dan pengolahan data.',
                            Icons.storage,
                          ),
                          (
                            'Pemeliharaan Sistem',
                            'Memperbaiki dan meningkatkan kualitas perangkat lunak.',
                            Icons.refresh,
                          ),
                        ];

                        return GridView.count(
                          crossAxisCount: count,
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio:
                              count == 1 ? 2.8 : 1.5,
                          children: [
                            for (final item in items)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFE1E9F5),
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(17),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      item.$3,
                                      color: kPrimary,
                                      size: 28,
                                    ),
                                    const SizedBox(height: 15),
                                    Text(
                                      item.$1,
                                      style: const TextStyle(
                                        color: kNavy,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        height: 1.6,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              // DATA DOSEN
              Container(
                key: dataKey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 42,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF142B53),
                      Color(0xFF214B91),
                    ],
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final title = const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kenali Tenaga Pendidik TRPL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Temukan informasi dosen Program Studi Teknologi Rekayasa Perangkat Lunak Politeknik Negeri Medan melalui direktori data dosen.',
                          style: TextStyle(
                            color: Color(0xFFD7E5FF),
                            fontSize: 13,
                            height: 1.8,
                          ),
                        ),
                      ],
                    );

                    final buttons = Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openDosen(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: kNavy,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 17,
                            ),
                          ),
                          icon: const Icon(Icons.people_alt_outlined),
                          label: const Text(
                            'Lihat Direktori Dosen',
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _login(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white70,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 17,
                            ),
                          ),
                          child: const Text(
                            'Login Admin',
                          ),
                        ),
                      ],
                    );

                    if (constraints.maxWidth > 700) {
                      return Row(
                        children: [
                          Expanded(child: title),
                          const SizedBox(width: 25),
                          buttons,
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        const SizedBox(height: 20),
                        buttons,
                      ],
                    );
                  },
                ),
              ),

              // FOOTER
              Container(
                color: const Color(0xFF0B1933),
                padding: const EdgeInsets.all(28),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRPL POLMED',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Sistem Informasi Data Dosen Program Studi Teknologi Rekayasa Perangkat Lunak, Politeknik Negeri Medan.',
                      style: TextStyle(
                        color: Color(0xFFB8C7DF),
                        height: 1.7,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 25),
                    Divider(color: Colors.white24),
                    SizedBox(height: 12),
                    Center(
                      child: Text(
                        '© 2026 Sistem Informasi Data Dosen TRPL Polmed. Kelompok 4.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9FB2D1),
                          fontSize: 10,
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
    );
  }
}

// WIDGET STATISTIK
class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF2861E8),
              fontSize: 29,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// WIDGET INFORMASI PROGRAM STUDI
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 205,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FD),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kPrimary),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: kNavy,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
