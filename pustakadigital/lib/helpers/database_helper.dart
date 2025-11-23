import 'package:sqflite/sqflite.dart'; // Mengimpor pustaka untuk interaksi dengan SQLite
import 'package:path/path.dart'; // Mengimpor pustaka untuk menangani path file/direktori
import '../models/book_data.dart'; // Mengimpor model data buku

// Kelas singleton untuk mengelola semua operasi database
class DatabaseHelper {
  static const _databaseName = "BookDatabase.db"; // Nama file database
  static const _databaseVersion = 1; // Versi database

  static const table = 'favorite_books'; // Nama tabel di database

  // Konstanta untuk nama kolom-kolom tabel
  static const columnId = 'id';
  static const columnTitle = 'title';
  static const columnAuthor = 'author';
  static const columnCategory = 'category';
  static const columnImageUrl = 'imageUrl';
  static const columnDescription = 'description';
  static const columnPrice = 'price';

  // Construktor pribadi untuk implementasi Singleton
  DatabaseHelper._privateConstructor();
  // Instance tunggal (Singleton) yang dapat diakses dari mana saja
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database; // Variabel untuk menyimpan instance database
  Future<Database> get database async {
    if (_database != null) return _database!; // Jika sudah ada, kembalikan yang sudah ada
    _database = await _initDatabase(); // Jika belum ada, inisialisasi database
    return _database!;
  }

  // Buka database (dan buat jika belum ada)
  _initDatabase() async {
    // Mendapatkan path lengkap ke database
    String path = join(await getDatabasesPath(), _databaseName);
    // Membuka atau membuat database, dan menjalankan _onCreate jika baru dibuat
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate);
  }

  // Perintah SQL untuk membuat tabel
  Future _onCreate(Database db, int version) async {
    // Menjalankan perintah SQL untuk membuat tabel 'favorite_books'
    await db.execute('''
          CREATE TABLE $table (
            $columnId TEXT PRIMARY KEY,       
            $columnTitle TEXT NOT NULL,
            $columnAuthor TEXT NOT NULL,
            $columnCategory TEXT NOT NULL,
            $columnImageUrl TEXT NOT NULL,
            $columnDescription TEXT NOT NULL,
            $columnPrice INTEGER NOT NULL
          )
          ''');
  }

  // Metode CRUD (Create, Read, Update, Delete)

  // Memasukkan (Create) data buku ke database
  Future<int> insert(Book book) async {
    Database db = await instance.database;
    // Menggunakan book.toMap() untuk data dan mengganti jika ID sudah ada
    return await db.insert(table, book.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Mengambil (Read) semua data buku favorit dari database
  Future<List<Book>> getFavoriteBooks() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(table); // Query semua baris

    // Mengkonversi List<Map> menjadi List<Book>
    return List.generate(maps.length, (i) {
      return Book.fromMap(maps[i]);
    });
  }

  // Menghapus (Delete) data buku berdasarkan ID
  Future<int> delete(String id) async {
    Database db = await instance.database;
    // Menghapus baris dengan ID yang cocok
    return await db.delete(table, where: '$columnId = ?', whereArgs: [id]);
  }

  // Mengecek apakah (Read) buku dengan ID tertentu sudah ada (Favorite)
  Future<bool> isFavorite(String id) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: '$columnId = ?',
      whereArgs: [id],
    );
    // Jika list tidak kosong, berarti buku ditemukan (favorit)
    return maps.isNotEmpty;
  }
}