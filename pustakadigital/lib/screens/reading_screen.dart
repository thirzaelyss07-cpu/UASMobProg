import 'dart:async';
import 'package:flutter/material.dart';
import '../models/book_data.dart';

// Widget utama (Stateful) untuk menampilkan konten buku dan mengelola status membaca.
class ReadingScreen extends StatefulWidget {
  final Book book; // Data buku yang akan dibaca.
  const ReadingScreen({super.key, required this.book});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  final ScrollController _scrollController = ScrollController(); // Mengontrol posisi gulir.
  double progress = 0.0; // Persentase progress membaca (0.0 - 1.0).
  int currentChapter = 0; // Index bab yang sedang aktif.
  bool showSlider = false; // Status visibility slider progress di bawah.
  Timer? _hideTimer; // Timer untuk menyembunyikan slider progress bar.

  late final List<String> chapters; // Daftar judul bab (data dummy).
  late final List<String> contents; // Daftar isi/konten per bab (data dummy).
  late final List<GlobalKey> _chapterKeys; // Key unik untuk setiap bab, digunakan untuk navigasi.

  @override
  void initState() {
    super.initState();

    //  Inisialisasi data dummy
    chapters = [
      "Bab 1: Pendahuluan",
      "Bab 2: Pembahasan",
      "Bab 3: Kesimpulan",
    ];
    contents = [
      // Konten Bab 1
      ("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut "
          "labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco "
          "laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in "
          "voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, "
          "sunt in culpa qui officia deserunt mollit anim id est laborum."),
      // Konten Bab 2
      ("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut "
          "labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco "
          "laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in "
          "voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, "
          "sunt in culpa qui officia deserunt mollit anim id est laborum."),
      // Konten Bab 3
      ("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut "
          "labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco "
          "laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in "
          "voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, "
          "sunt in culpa qui officia deserunt mollit anim id est laborum."),
    ];

    // Buat GlobalKey sebanyak jumlah bab
    _chapterKeys = List.generate(chapters.length, (_) => GlobalKey());

    // Listener untuk memperbarui progress saat menggulir
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      final pos = _scrollController.offset; // Posisi gulir saat ini
      setState(() {
        // Hitung persentase progress
        progress = max > 0 ? (pos / max).clamp(0.0, 1.0) : 0.0;
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  // Fungsi untuk melompat ke bab tertentu menggunakan GlobalKey
  Future<void> _goToChapter(int index) async {
    final ctx = _chapterKeys[index].currentContext;

    setState(() => currentChapter = index); // Set bab yang sedang aktif
    Navigator.of(context).maybePop(); // Tutup Drawer (Daftar Bab)

    if (ctx == null) {
      _scrollController.jumpTo(0);
      return;
    }

    // Gulir ke bab yang ditargetkan dengan animasi
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: 0.0,
    );
  }

  // Fungsi untuk menampilkan slider progress bar sementara
  void _showSliderTemporarily() {
    setState(() => showSlider = true); // Tampilkan slider

    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      setState(() => showSlider = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    const bookPageColor = Color(0xFFFDF6E3);

    return Scaffold(
      backgroundColor: bookPageColor,
      appBar: AppBar(
        title: Text(widget.book.title, style: const TextStyle(color: Colors.black87)),
        backgroundColor: bookPageColor,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          // Tombol Ikon untuk membuka EndDrawer (Daftar Isi).
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),

      // EndDrawer (Daftar Bab / Table of Contents)
      endDrawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Judul Daftar Bab
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Daftar Bab', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  itemCount: chapters.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        chapters[index],
                        style: TextStyle(
                          color: currentChapter == index ? Colors.blueAccent : Colors.white,
                          fontWeight: currentChapter == index ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      onTap: () => _goToChapter(index), // Lompat ke bab saat diklik
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // Konten Pembaca Buku
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showSliderTemporarily,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // Membuat widget untuk setiap bab secara dinamis
            children: List.generate(chapters.length, (i) {
              return Container(
                key: _chapterKeys[i],
                padding: const EdgeInsets.only(bottom: 36.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul Bab
                    Text(
                      chapters[i],
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Konten Teks Bab
                    Text(
                      contents[i],
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 17,
                        height: 1.6,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),

      // Bottom Navigation Bar (Slider Progress)
      bottomNavigationBar: AnimatedOpacity(
        opacity: showSlider ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: showSlider
            ? SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Slider(
                value: progress,
                onChanged: (value) {
                  if (!_scrollController.hasClients) return;
                  final max = _scrollController.position.maxScrollExtent;
                  final target = value * max;
                  _scrollController.jumpTo(target);
                },
              ),
            ],
          ),
        )
            : const SizedBox.shrink(),
      ),
    );
  }
}