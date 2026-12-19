import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

// =========================================================
// BOOK CUBIT (CRUD BUKU)
// =========================================================

class BookCubit extends Cubit<BookState> {
  final ApiService api;

  BookCubit(this.api) : super(const BookState());

  Future<void> loadBooks() async {
    emit(BookState(books: state.books, isLoading: true));
    try {
      final books = await api.getBooks();
      emit(BookState(books: books));
    } on ApiException catch (e) {
      emit(BookState(books: state.books, errorText: e.message));
    }
  }

  Future<void> loadBookDetail(int id) async {
    try {
      final book = await api.getBook(id);
      emit(BookState(books: _replaceBook(book)));
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
    }
  }

  Future<bool> createBook(
    String judul,
    String penulis,
    String penerbit,
    String tahunTerbit,
    String stok, {
    UploadFile? cover,
  }) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      final newBook = await api.createBook(
        judul,
        penulis,
        penerbit,
        tahunTerbit,
        stok,
        cover: cover,
      );
      emit(BookState(
        books: [newBook, ...state.books],
        message: 'Buku berhasil ditambahkan 📚',
      ));
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> updateBook(
    int id,
    String judul,
    String penulis,
    String penerbit,
    String tahunTerbit,
    String stok, {
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      final updated = await api.updateBook(
        id,
        judul,
        penulis,
        penerbit,
        tahunTerbit,
        stok,
        cover: cover,
        removeCover: removeCover,
      );
      emit(BookState(
        books: _replaceBook(updated),
        message: 'Data buku berhasil diubah ✏️',
      ));
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> deleteBook(int id) async {
    emit(BookState(books: state.books, isSaving: true));
    try {
      await api.deleteBook(id);
      emit(BookState(
        books: state.books.where((b) => b.id != id).toList(),
        message: 'Buku berhasil dihapus 🗑️',
      ));
      return true;
    } on ApiException catch (e) {
      emit(BookState(books: state.books, message: e.message, isError: true));
      return false;
    }
  }

  List<Book> _replaceBook(Book newBook) {
    return state.books.map((b) => b.id == newBook.id ? newBook : b).toList();
  }
}
