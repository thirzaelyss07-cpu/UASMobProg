class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String imageUrl;
  final String description;
  final int price;

  // Construktor utama untuk membuat objek Book.
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.imageUrl,
    required this.description,
    required this.price,
  });

  // Factory constructor untuk membuat objek Book dari Map data JSON Google Books API.
  factory Book.fromGoogleApi(Map<String, dynamic> map) {
    final volume = map['volumeInfo'] ?? {}; // Ambil data volume (judul, penulis, dll.)
    final saleInfo = map['saleInfo'] ?? {}; // Ambil data penjualan (harga)

    // Ambil ID buku dari API
    final String apiId = map['id'] ?? 'temp_id_${DateTime.now().millisecondsSinceEpoch}';

    return Book(
      id: apiId,
      title: volume['title'] ?? 'Tanpa Judul',
      // Menggabungkan List penulis menjadi String yang dipisahkan koma.
      author: (volume['authors'] != null)
          ? (volume['authors'] as List).join(', ')
          : 'Tidak diketahui',
      // Mengambil kategori pertama jika ada.
      category: (volume['categories'] != null)
          ? (volume['categories'] as List).first
          : 'Tidak diketahui',
      // Mengambil URL thumbnail, memberikan placeholder jika tidak ada.
      imageUrl: volume['imageLinks']?['thumbnail'] ??
          'https://via.placeholder.com/150',
      description: volume['description'] ?? '',
      // Mengambil harga, mengubahnya menjadi integer, default 0 jika tidak ada.
      price: saleInfo['listPrice']?['amount']?.toInt() ?? 0,
    );
  }

  // Mengubah objek Book menjadi Map<String, dynamic> agar dapat disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'imageUrl': imageUrl,
      'description': description,
      'price': price,
    };
  }

  // Factory constructor untuk membuat objek Book dari Map data yang diambil dari SQLite.
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as String,
      title: map['title'] as String,
      author: map['author'] as String,
      category: map['category'] as String,
      imageUrl: map['imageUrl'] as String,
      description: map['description'] as String,
      price: map['price'] as int,
    );
  }
}