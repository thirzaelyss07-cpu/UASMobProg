import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/book_data.dart';
import '../widgets/book_list_tile.dart';
import 'book_detail_screen.dart';

// Widget Stateful untuk menampilkan daftar buku favorit pengguna
class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  // Memastikan State memiliki nama publik (MyLibraryScreenState) agar dapat diakses oleh GlobalKey
  State<MyLibraryScreen> createState() => MyLibraryScreenState();
}

// Class State yang berisi logika tampilan dan data
class MyLibraryScreenState extends State<MyLibraryScreen> {
  List<Book> _currentFavoriteBooks = []; // Daftar buku favorit yang saat ini ditampilkan
  bool _isLoading = true; // State untuk mengontrol tampilan loading

  @override
  void initState() {
    super.initState();
    _loadFavorites(); // Muat data favorit saat pertama kali layar dibuat
  }

  // Dipanggil oleh MainScreen saat tab "Pustaka Saya" diklik
  // Fungsi publik yang dipanggil dari luar menggunakan GlobalKey
  void refreshList() {
    if (mounted) {
      _loadFavorites();
    }
  }

  // Fungsi memuat favorit yang mengontrol state loading
  void _loadFavorites() async {
    // Tampilkan loading screen sebelum fetch
    setState(() {
      _isLoading = true;
    });

    final books = await DatabaseHelper.instance.getFavoriteBooks(); // Ambil data dari SQLite

    // Sembunyikan loading screen setelah data siap
    if (mounted) {
      setState(() {
        _currentFavoriteBooks = books;
        _isLoading = false;
      });
    }
  }

  // Fungsi yang menangani penghapusan buku (dipicu oleh Dismissible)
  void _handleDismiss(String bookId, int index, String title) async {
    await DatabaseHelper.instance.delete(bookId); // Hapus dari database

    // Update state lokal (hapus dari List)
    if (mounted) {
      setState(() {
        _currentFavoriteBooks.removeAt(index);
      });
    }

    // Tampilkan Snackbar konfirmasi penghapusan
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title dihapus dari pustaka'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Tampilkan loading jika _isLoading = true
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Tampilkan pesan kosong jika daftar buku kosong
    if (_currentFavoriteBooks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books_outlined, size: 64, color: colorScheme.outline.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Pustaka Anda masih kosong.', style: TextStyle(color: colorScheme.onBackground.withOpacity(0.7))),
          ],
        ),
      );
    }

    // Tampilan data (ListView)
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _currentFavoriteBooks.length,
      itemBuilder: (context, index) {
        final book = _currentFavoriteBooks[index];

        // Container Interaktif (GestureDetector & Navigator.push)
        return GestureDetector(
          onTap: () async {
            // Navigasi dan Tunggu Hasil (Hasil = _hasFavoriteStatusChanged dari BookDetailScreen)
            final bool? shouldRefresh = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookDetailScreen(book: book),
              ),
            );

            // Periksa Hasil: Jika detail screen mengembalikan TRUE (status favorit berubah), muat ulang.
            if (shouldRefresh == true) {
              _loadFavorites(); // Muat ulang data dari database
            }
          },

          // Logika Dismissible (Geser untuk Hapus)
          child: Dismissible(
            key: Key(book.id),
            direction: DismissDirection.endToStart,

            background: Container(
              color: Colors.redAccent,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),

            // Konfirmasi sebelum penghapusan dilakukan
            confirmDismiss: (direction) async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                ),
              );
              return confirm == true;
            },

            onDismissed: (direction) {
              _handleDismiss(book.id, index, book.title);
            },
            child: BookListTile(book: book), // Widget tampilan setiap item buku
          ),
        );
      },
    );
  }
}