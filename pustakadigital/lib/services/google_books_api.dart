import 'dart:convert'; // Untuk mengelola JSON (jsonDecode)
import 'package:http/http.dart' as http; // Untuk melakukan HTTP request
import '../models/book_data.dart';

// Kelas yang bertanggung jawab untuk semua interaksi dengan Google Books API
class BookApiService {
  // Base URL untuk Google Books API Volumes
  static const String baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  // --- Metode untuk mencari buku berdasarkan query teks ---
  static Future<List<Book>> searchBooks(String query) async {
    // Bangun URI dengan query, batasan 20 hasil, dan proyeksi penuh
    final response = await http.get(
      Uri.parse('$baseUrl?q=$query&maxResults=20&projection=full'),
    );

    // Jika kode status bukan 200 (OK), kembalikan list kosong
    if (response.statusCode != 200) return [];

    // Decode response body dari JSON
    final data = jsonDecode(response.body);
    // Jika tidak ada item (buku) ditemukan, kembalikan list kosong
    if (data['items'] == null) return [];

    List<Book> books = [];

    // Iterasi melalui setiap item (buku) yang ditemukan
    for (var item in data['items']) {
      final volumeInfo = item['volumeInfo'] ?? {}; // Informasi umum buku
      final String apiId = item['id'] ?? 'temp_id_${DateTime.now().millisecondsSinceEpoch}';

      // Ambil URL gambar, gunakan placeholder jika null
      final rawImage = volumeInfo['imageLinks']?['thumbnail'] ??
          'https://via.placeholder.com/150';
      final imageUrl = rawImage.startsWith('http://')
          ? rawImage.replaceFirst('http://', 'https://')
          : rawImage;

      final description = volumeInfo['description'] ?? 'Tidak ada deskripsi.';

      // Menggabungkan daftar penulis menjadi satu string
      final authors = (volumeInfo['authors'] != null)
          ? (volumeInfo['authors'] as List).join(', ')
          : 'Unknown';

      final saleInfo = item['saleInfo'] ?? {}; // Informasi penjualan

      // Parsing harga, default 100000 jika harga tidak tersedia
      final int bookPrice = (saleInfo['listPrice']?['amount'] as num?)?.toInt() ?? 100000;

      // Tambahkan objek Book ke list
      books.add(
        Book(
          id: apiId,
          title: volumeInfo['title'] ?? 'No Title',
          author: authors,
          // Ambil kategori pertama (jika ada)
          category: (volumeInfo['categories'] != null && volumeInfo['categories'].isNotEmpty)
              ? volumeInfo['categories'][0]
              : 'General',
          imageUrl: imageUrl,
          description: description,
          price: bookPrice,
        ),
      );
    }

    return books;
  }

  // --- Metode untuk mengambil detail buku tunggal berdasarkan ID ---
  static Future<Book?> fetchBookDetail(String bookId) async {
    // Hit API menggunakan ID buku
    final response =
    await http.get(Uri.parse('$baseUrl/$bookId?projection=full'));

    // Jika kode status bukan 200 (OK), kembalikan null
    if (response.statusCode != 200) return null;

    // Decode data buku tunggal
    final item = jsonDecode(response.body);
    final volumeInfo = item['volumeInfo'] ?? {};
    final saleInfo = item['saleInfo'] ?? {};
    final String apiId = item['id'] ?? bookId;

    final rawImage = volumeInfo['imageLinks']?['thumbnail'] ?? '';
    final imageUrl = rawImage.startsWith('http://')
        ? rawImage.replaceFirst('http://', 'https://')
        : rawImage;

    final description = volumeInfo['description'] ?? 'Tidak ada deskripsi.';
    final authors = (volumeInfo['authors'] != null)
        ? (volumeInfo['authors'] as List).join(', ')
        : 'Unknown';

    // Parsing harga dengan penanganan null yang lebih eksplisit
    final int bookPrice = (saleInfo['listPrice'] != null &&
        saleInfo['listPrice']['amount'] != null)
        ? (saleInfo['listPrice']['amount'] as num).toInt()
        : 100000; // Harga default jika tidak ada info penjualan

    // Buat dan kembalikan objek Book
    return Book(
      id: apiId,
      title: volumeInfo['title'] ?? '',
      author: authors,
      category: (volumeInfo['categories'] != null && volumeInfo['categories'].isNotEmpty)
          ? volumeInfo['categories'][0]
          : 'General',
      imageUrl: imageUrl,
      description: description,
      price: bookPrice,
    );
  }
}