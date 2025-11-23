import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pustakadigital/screens/main_screen.dart';

// Layar Stateful untuk memilih kategori minat pengguna
class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({super.key});

  @override
  State<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  // Data kategori yang tersedia
  final Map<String, IconData> _categoryData = {
    'Pengembangan Diri': Icons.self_improvement,
    'Pendidikan': Icons.menu_book,
    'Novel': Icons.book,
    'Ekonomi': Icons.currency_exchange,
  };

  final Set<String> _selectedCategories = {}; // Set untuk menyimpan kategori yang dipilih
  String? _userName; // Menyimpan nama pengguna yang dimuat dari Hive

  @override
  void initState() {
    super.initState();
    _loadUserName(); // Muat nama pengguna saat inisialisasi
  }

  // Fungsi Mengambil nama pengguna dari Hive
  void _loadUserName() async {
    final userBox = Hive.box('userBox'); // Akses Hive Box 'userBox'
    final activeUserEmail = userBox.get('activeUserEmail') as String?; // Dapatkan email user aktif
    String name = 'Pengguna'; // Nilai default

    if (activeUserEmail != null) {
      final userData = userBox.get(activeUserEmail) as Map<dynamic, dynamic>?; // Ambil data Map user
      // Ambil nama dari data user, jika null tetap 'Pengguna'
      name = userData?['name'] as String? ?? 'Pengguna';
    }

    // Set state nama pengguna
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  // Fungsi untuk menambah/menghapus kategori dari Set yang dipilih
  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  // Fungsi untuk navigasi ke MainScreen setelah memilih
  void _navigateToMainScreen() {
    if (_selectedCategories.isEmpty) {
      // Tampilkan Snackbar jika tidak ada kategori yang dipilih
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih minimal satu kategori.'),
        ),
      );
    } else {
      // Navigasi menggantikan (pushReplacement) layar saat ini ke MainScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainScreen(
            selectedCategories: _selectedCategories.toList(), // Kirim daftar kategori terpilih
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Menampilkan Nama Pengguna yang dimuat dari Hive
                  Text(
                    'Selamat Datang, ${_userName ?? 'Pengguna'}!', // Fallback jika nama masih null
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih kategori buku yang Anda minati.',
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onBackground.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            // Bagian Grid: Daftar Kategori yang Dapat Dipilih
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 kolom
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1 / 1,
                ),
                itemCount: _categoryData.length,
                itemBuilder: (context, index) {
                  final category = _categoryData.keys.elementAt(index);
                  final icon = _categoryData.values.elementAt(index);
                  final isSelected = _selectedCategories.contains(category);

                  // Card Kategori Interaktif
                  return Card(
                    color: isSelected ? colorScheme.primary : colorScheme.surface,
                    // Mengubah tampilan Card berdasarkan status terpilih
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: isSelected
                          ? BorderSide(color: colorScheme.onPrimary, width: 2)
                          : BorderSide.none,
                    ),
                    child: InkWell( // Membuat Card dapat diklik
                      onTap: () => _toggleCategory(category),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 48),
                          const SizedBox(height: 12),
                          Text(category),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bagian Tombol Lanjutkan
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton(
                onPressed: _navigateToMainScreen, // Panggil fungsi navigasi
                child: const Text('Lanjutkan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}