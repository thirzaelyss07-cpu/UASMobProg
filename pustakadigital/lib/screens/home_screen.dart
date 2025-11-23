import 'package:flutter/material.dart';
import '../models/book_data.dart';
import '../widgets/book_card.dart';
import '../services/google_books_api.dart';

// Widget Stateful untuk menampilkan daftar buku yang direkomendasikan
class HomeScreen extends StatefulWidget {
  final List<String> selectedCategories; // Kategori yang dipilih oleh pengguna
  const HomeScreen({super.key, required this.selectedCategories});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Book>> _bookFuture; // Future untuk menampung hasil pemanggilan API

  @override
  void initState() {
    super.initState();
    _bookFuture = fetchBooks(); // Mulai memuat data saat inisialisasi
  }

  // Fungsi untuk mengambil buku dari API secara paralel berdasarkan kategori
  Future<List<Book>> fetchBooks() async {
    final List<String> categories = widget.selectedCategories;

    // Jika tidak ada kategori yang dipilih, gunakan query umum
    if (categories.isEmpty) {
      return BookApiService.searchBooks('new releases');
    }

    // Buat daftar Future (Panggilan API dimulai secara paralel untuk setiap kategori)
    List<Future<List<Book>>> futures = [];
    for (String category in categories) {
      futures.add(BookApiService.searchBooks(category));
    }

    List<Book> allBooks = [];

    try {
      // Tunggu semua Future selesai menggunakan Future.wait
      List<List<Book>> results = await Future.wait(futures);

      // Gabungkan semua daftar hasil ke dalam satu list
      for (var list in results) {
        allBooks.addAll(list);
      }
    } catch (e) {
      // Penanganan error jika salah satu atau lebih panggilan API gagal
      debugPrint('Error during concurrent API calls: $e');
      throw Exception('Gagal memuat data buku secara paralel. Coba lagi.');
    }

    // Hapus duplikasi buku berdasarkan ID unik
    final Map<String, Book> uniqueBookMap = {};
    for (var book in allBooks) {
      uniqueBookMap[book.id] = book;
    }

    return uniqueBookMap.values.toList(); // Kembalikan daftar buku unik
  }

  // Fungsi ini dipanggil ketika properti widget (selectedCategories) berubah
  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cek apakah daftar kategori berubah
    if (oldWidget.selectedCategories.join() != widget.selectedCategories.join()) {
      setState(() {
        _bookFuture = fetchBooks(); // Muat ulang data
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // FutureBuilder mengelola tampilan UI berdasarkan status Future (_bookFuture)
    return FutureBuilder<List<Book>>(
      future: _bookFuture,
      builder: (context, snapshot) {
        // State: LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // State: ERROR
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Terjadi kesalahan saat memuat data:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          );
        }

        // State: SUCCESS (tapi data kosong)
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Tidak ada buku yang cocok dengan kategori pilihan Anda. Harap coba kategori lain yang lebih umum.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.onBackground.withOpacity(0.7)),
              ),
            ),
          );
        }

        // State: SUCCESS (data ada)
        final displayedBooks = snapshot.data!;

        // Menampilkan daftar buku dalam format ListView (Header) dan GridView
        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Judul/Header Rekomendasi
            Text(
              '📚 Rekomendasi Buku Untuk Anda',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: colorScheme.onBackground),
            ),
            const SizedBox(height: 16),
            // GridView untuk menampilkan kartu buku
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.55,
              ),
              itemCount: displayedBooks.length,
              itemBuilder: (context, index) =>
                  BookCard(book: displayedBooks[index]),
            ),
          ],
        );
      },
    );
  }
}