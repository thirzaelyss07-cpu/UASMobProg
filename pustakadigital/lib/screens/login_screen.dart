import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'register_screen.dart';
import 'category_selection_screen.dart';

// Widget Stateful untuk menangani login pengguna
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controller untuk mengambil input dari field Email dan Password
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>(); // Key untuk validasi formulir
  bool _obscurePassword = true; // State untuk menyembunyikan/menampilkan password

  // Fungsi utama untuk menangani proses login
  void _login() async {
    // Validasi formulir; jika gagal, hentikan proses
    if (!_formKey.currentState!.validate()) return;

    final userBox = Hive.box('userBox'); // Akses Hive Box yang menyimpan data pengguna
    final inputEmail = emailController.text.trim();
    final inputPassword = passwordController.text.trim();

    // 1. Cek apakah email terdaftar (apakah key ada di Hive)
    if (!userBox.containsKey(inputEmail)) {
      if (mounted) {
        // Tampilkan error jika email tidak ditemukan
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email tidak terdaftar!'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    }

    // Ambil data user dari Hive (berupa Map<dynamic, dynamic>)
    final userData = userBox.get(inputEmail) as Map<dynamic, dynamic>?;

    // Bandingkan password yang dimasukkan dengan yang tersimpan
    final savedPassword = userData?['password'];

    if (savedPassword == inputPassword) {
      // Login Sukses

      // Simpan status dan email user yang sedang aktif di Hive
      await userBox.put('activeUserEmail', inputEmail);
      await userBox.put('isLoggedIn', true);

      // Navigasi menggantikan layar saat ini ke CategorySelectionScreen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CategorySelectionScreen()),
        );
      }
    } else {
      // Password Salah
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email atau password salah!'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121E),
      body: Center(
        child: SingleChildScrollView( // Memastikan konten dapat digulir
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey, // Menghubungkan Form dengan GlobalKey
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Judul "Login"
                const Text('Login', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 30),

                // Input Field Email
                TextFormField(
                  controller: emailController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white54), borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (value) {
                    // Validasi Email: cek kosong dan format Regex
                    if (value == null || value.isEmpty) return 'Email tidak boleh kosong';
                    final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
                    if (!emailRegex.hasMatch(value)) return 'Masukkan format email yang benar (contoh: user@domain.com)';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Input Field Password
                TextFormField(
                  controller: passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white54), borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), borderRadius: BorderRadius.circular(12)),
                    // Tombol Toggle visibility password
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    // Validasi Password: cek kosong
                    if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Tombol Login
                ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),

                // Tombol Navigasi ke Halaman Pendaftaran
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  child: const Text('Belum punya akun? Daftar di sini', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}