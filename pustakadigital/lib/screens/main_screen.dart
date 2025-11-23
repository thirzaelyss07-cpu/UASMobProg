import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'category_selection_screen.dart';
import 'login_screen.dart';
import 'my_library_screen.dart';

// Widget Stateful yang berfungsi sebagai container utama dengan Bottom Navigation Bar
class MainScreen extends StatefulWidget {
  final List<String> selectedCategories; // Kategori yang dipilih, dilewatkan ke HomeScreen

  const MainScreen({super.key, required this.selectedCategories});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Index item yang aktif di BottomNavigationBar
  // GlobalKey untuk mengakses State dari MyLibraryScreen
  final GlobalKey<MyLibraryScreenState> _libraryKey = GlobalKey<MyLibraryScreenState>();

  late final List<Widget> _widgetOptions; // Daftar halaman yang akan ditampilkan

  @override
  void initState() {
    super.initState();
    // Inisialisasi daftar widget/halaman
    _widgetOptions = <Widget>[
      HomeScreen(selectedCategories: widget.selectedCategories),
      SearchScreen(selectedCategories: widget.selectedCategories),
      MyLibraryScreen(key: _libraryKey), // MyLibraryScreen menggunakan GlobalKey
    ];
  }

  // Fungsi yang dipanggil saat item Bottom Navigation Bar diklik
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Perbarui index yang dipilih
    });

    // Panggil fungsi refreshList() di MyLibraryScreen (index 2) secara manual
    if (index == 2) {
      _libraryKey.currentState?.refreshList();
    }
  }

  // Fungsi yang dipanggil saat tombol back fisik (system back) ditekan
  Future<bool> _onWillPop() async {
    // Navigasi menggantikan ke CategorySelectionScreen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CategorySelectionScreen()),
    );
    return false; // Mencegah pop default
  }

  Future<void> _logout() async {
    // Tampilkan dialog konfirmasi logout
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Apakah anda ingin keluar?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent), child: const Text("Keluar")),
        ],
      ),
    );

    if (confirm == true) {
      // Akses Hive Box
      final userBox = Hive.box('userBox');
      // Set status login menjadi false
      await userBox.put('isLoggedIn', false);
      // Hapus email pengguna aktif
      await userBox.delete('activeUserEmail');

      if (context.mounted) {
        // Navigasi menggantikan ke LoginScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );

        // Tampilkan Snackbar sukses
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Berhasil logout"), backgroundColor: Colors.green, duration: Duration(seconds: 2)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sudut Baca'),
          // Tombol back di AppBar
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const CategorySelectionScreen()),
              );
            },
          ),
          actions: [
            // Tombol Logout
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
          ],
        ),
        body: _widgetOptions.elementAt(_selectedIndex), // Menampilkan halaman yang dipilih
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Rekomendasi'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Pencarian'),
            BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Pustaka Saya'),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped, // Panggil fungsi saat diklik
          backgroundColor: const Color(0xFF1F1F1F),
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.grey,
        ),
      ),
    );
  }
}