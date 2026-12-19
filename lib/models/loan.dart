import 'book.dart';
import 'user.dart';

// =========================================================
// MODEL LOAN (PEMINJAMAN BUKU)
// =========================================================

class Loan {
  final int id;
  final int bookId;
  final int userId;
  final String tanggalPinjam;
  final String? tanggalKembali;
  final String status; // "Dipinjam" / "Dikembalikan"
  final Book? book;
  final User? user;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.tanggalPinjam,
    this.tanggalKembali,
    required this.status,
    this.book,
    this.user,
    this.createdAt,
    this.updatedAt,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: json['tanggal_pinjam'] ?? '',
      tanggalKembali: json['tanggal_kembali'],
      status: json['status'] ?? 'Dipinjam',
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(json['book'])
          : null,
      user: json['user'] is Map<String, dynamic>
          ? User.fromJson(json['user'])
          : null,
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  bool get isReturned => status.toLowerCase() == 'dikembalikan';
}
