import 'package:flutter/material.dart';
import 'package:pustakadigital/screens/reading_screen.dart';
import '../helpers/database_helper.dart';
import '../models/book_data.dart';
import 'checkout_screen.dart';

// Widget Stateful untuk menampilkan detail buku tertentu
class BookDetailScreen extends StatefulWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _isFavorite = false;
  bool _hasFavoriteStatusChanged = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite(); // Cek status favorit saat widget pertama kali dibuat
  }

  // Fungsi asinkron untuk memeriksa status favorit dari database
  void _checkIfFavorite() async {
    final isFav = await DatabaseHelper.instance.isFavorite(widget.book.id);
    // Memperbarui state jika widget masih aktif
    if (mounted) {
      setState(() => _isFavorite = isFav);
    }
  }

  // Fungsi untuk menambah/menghapus buku dari favorit (Pustaka Saya)
  void _toggleFavorite() async {
    final db = DatabaseHelper.instance;
    String message;

    if (_isFavorite) {
      // Logic untuk MENGHAPUS dari database
      await db.delete(widget.book.id);
      message = '${widget.book.title} dihapus dari Pustaka Saya';
      _hasFavoriteStatusChanged = true;
    } else {
      // Logic untuk MENAMBAH ke database
      await db.insert(widget.book);
      message = '${widget.book.title} ditambahkan ke Pustaka Saya';
      _hasFavoriteStatusChanged = true;
    }

    // Menampilkan feedback kepada pengguna (Snackbar)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );

    // Memperbarui state lokal (_isFavorite) secara langsung.
    if (mounted) {
      setState(() {
        _isFavorite = !_isFavorite;
      });
    }
  }

  // Fungsi untuk mengirim sinyal refresh saat keluar
  void _sendRefreshSignalAndPop() {
    Navigator.pop(context, _hasFavoriteStatusChanged);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return WillPopScope(
      // Mengontrol tombol back fisik (System Back Button) / Gestur Swipe
      onWillPop: () async {
        _sendRefreshSignalAndPop();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          // Mengontrol tombol back di AppBar (leading icon)
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _sendRefreshSignalAndPop,
          ),
          title: Text(widget.book.title),
          actions: [
            // Tombol Ikon Favorite (Heart)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.redAccent : null,
              ),
              onPressed: _toggleFavorite,
              tooltip: 'Simpan ke Pustaka Saya',
            )
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Gambar Sampul Buku
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(widget.book.imageUrl,
                      height: 250, fit: BoxFit.cover),
                ),
                const SizedBox(height: 20),
                // Judul Buku
                Text(widget.book.title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: colorScheme.onBackground),
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                // Penulis
                Text('oleh ${widget.book.author}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: colorScheme.onBackground.withOpacity(0.7))),
                const SizedBox(height: 15),
                // Harga
                Text(
                  'Harga: Rp ${widget.book.price.toStringAsFixed(0)}',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
                ),
                const SizedBox(height: 20),
                // Deskripsi
                Text(
                  widget.book.description,
                  textAlign: TextAlign.justify,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: colorScheme.onBackground.withOpacity(0.9)),
                ),
                const SizedBox(height: 30),
                // Tombol Baca Online
                ElevatedButton.icon(
                  icon: const Icon(Icons.chrome_reader_mode_outlined),
                  label: const Text('Baca Online'),
                  onPressed: () {
                    // Navigasi ke ReadingScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReadingScreen(book: widget.book),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Tombol Pemesanan Buku Fisik
                ElevatedButton.icon(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Pemesanan Buku Fisik'),
                  onPressed: () {
                    // Navigasi ke CheckoutScreen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckoutScreen(book: widget.book),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}