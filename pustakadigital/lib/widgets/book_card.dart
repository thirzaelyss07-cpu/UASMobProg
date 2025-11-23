import 'package:flutter/material.dart';
import '../models/book_data.dart';
import '../screens/book_detail_screen.dart';

class BookCard extends StatelessWidget {
  final Book book;
  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Navigasi ke BookDetailScreen saat card di-tap
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookDetailScreen(book: book),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Bagian Gambar Buku (Cover) ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.network(
                  book.imageUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: colorScheme.surface,
                    child: Center(
                      child: Icon(
                          Icons.image_not_supported,
                          color: colorScheme.onSurface.withOpacity(0.5),
                          size: 48
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // --- Bagian Detail Teks ---
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Buku
                  Text(
                    book.title,
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Penulis
                  Text(
                    book.author,
                    style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Harga
                  Text(
                    'Rp ${book.price.toStringAsFixed(0)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.primary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}