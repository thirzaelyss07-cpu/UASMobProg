import 'package:flutter/material.dart';
import '../models/book_data.dart';
import '../widgets/book_list_tile.dart';
import '../services/google_books_api.dart';

class SearchScreen extends StatefulWidget {
  final List<String> selectedCategories; // Kategori yang dipilih user dari halaman sebelumnya
  const SearchScreen({super.key, required this.selectedCategories});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController(); // Controller untuk input teks pencarian

  late Future<List<Book>> _allBooksFuture; // Future untuk menampung hasil pemanggilan API
  List<Book> _masterBookList = [];
  List<Book> _displayedBooks = [];

  // Daftar semua kategori yang dicari oleh aplikasi
  final List<String> _allAppCategories = [
    'Pengembangan Diri',
    'Pendidikan',
    'Novel',
    'Ekonomi',
  ];

  @override
  void initState() {
    super.initState();
    // Panggil fungsi untuk mengambil buku dari semua kategori yang ada
    _allBooksFuture = _fetchAllCategories();
    // Tambahkan listener untuk memanggil _runFilter setiap kali teks di TextField berubah
    _searchController.addListener(() => _runFilter(_searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Menggunakan BookApiService untuk mengambil buku dari semua kategori secara paralel
  Future<List<Book>> _fetchAllCategories() async {
    // Buat daftar Future (panggilan API) untuk setiap kategori
    List<Future<List<Book>>> futures = [];
    for (String category in _allAppCategories) {
      futures.add(BookApiService.searchBooks(category));
    }

    final results = await Future.wait(futures);

    // Gabungkan hasil dan hapus duplikasi (menggunakan Map)
    final Map<String, Book> uniqueBookMap = {};
    for (var bookList in results) {
      for (var book in bookList) {
        // Hapus duplikasi berdasarkan ID buku
        uniqueBookMap[book.id] = book;
      }
    }

    final List<Book> allBooks = uniqueBookMap.values.toList();

    if (mounted) {
      setState(() {
        _masterBookList = allBooks;
        // Filter awal: Tampilkan buku yang sesuai dengan kategori pilihan user
        _resetDisplayToSelectedCategories();
      });
    }
    return allBooks;
  }

  // Filter tampilan awal (berdasarkan kategori user)
  void _resetDisplayToSelectedCategories() {
    if (widget.selectedCategories.isEmpty) {
      // Jika user tidak memilih kategori, tampilkan semua buku
      _displayedBooks = _masterBookList;
    } else {
      // Filter master list: Hanya tampilkan buku yang kategorinya cocok dengan pilihan user
      _displayedBooks = _masterBookList.where((book) {
        return widget.selectedCategories.contains(book.category);
      }).toList();

      // Fallback: Jika filter kategori user menghasilkan list kosong, tampilkan semua (agar layar tidak kosong)
      if (_displayedBooks.isEmpty && _masterBookList.isNotEmpty) {
        _displayedBooks = _masterBookList;
      }
    }
  }

  // FILTER PENCARIAN (Cari di SELURUH _masterBookList)
  void _runFilter(String enteredKeyword) {
    if (enteredKeyword.isEmpty) {
      // Jika keyword kosong, kembalikan tampilan ke filter kategori user
      setState(() {
        _resetDisplayToSelectedCategories();
      });
    } else {
      // Jika ada keyword, cari di SELURUH master list (judul atau penulis)
      List<Book> results = _masterBookList
          .where((book) =>
      book.title.toLowerCase().contains(enteredKeyword.toLowerCase()) ||
          book.author.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();

      setState(() {
        _displayedBooks = results; // Perbarui daftar yang ditampilkan
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search Bar (TextField)
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Cari judul atau penulis...',
              hintText: 'Mencari di semua kategori...',
              prefixIcon: const Icon(Icons.search),
              // Tombol X untuk membersihkan teks jika ada isi
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _runFilter(''); // Panggil filter kosong untuk reset tampilan
                },
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: colorScheme.surfaceVariant.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 20),

          // List Buku
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _allBooksFuture,
              builder: (context, snapshot) {
                // --- LOADING STATE ---
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text("Memuat koleksi buku..."),
                      ],
                    ),
                  );
                }

                // Error state
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Gagal memuat data: ${snapshot.error}',
                      style: TextStyle(color: colorScheme.error),
                    ),
                  );
                }

                // Cek _displayedBooks, yang merupakan hasil filter/pencarian saat ini
                if (_displayedBooks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: colorScheme.outline),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isNotEmpty
                              ? 'Buku tidak ditemukan.'
                              : 'Tidak ada data buku yang cocok dengan kategori awal Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: colorScheme.onBackground.withOpacity(0.7)),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  // Menggunakan _displayedBooks yang sudah difilter/dicari
                  itemCount: _displayedBooks.length,
                  itemBuilder: (context, index) =>
                      BookListTile(book: _displayedBooks[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}