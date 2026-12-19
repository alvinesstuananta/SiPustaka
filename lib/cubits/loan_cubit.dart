import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/loan.dart';
import '../services/api_service.dart';
import 'loan_state.dart';

// =========================================================
// LOAN CUBIT (PEMINJAMAN BUKU)
// =========================================================

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;

  LoanCubit(this.api) : super(const LoanState());

  Future<void> loadLoans() async {
    emit(LoanState(loans: state.loans, isLoading: true));
    try {
      final loans = await api.getLoans();
      emit(LoanState(loans: loans));
    } on ApiException catch (e) {
      emit(LoanState(loans: state.loans, errorText: e.message));
    }
  }

  Future<bool> createLoan(
    int bookId, {
    String? tanggalPinjam,
    String? tanggalKembali,
  }) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      final loan = await api.createLoan(
        bookId,
        tanggalPinjam: tanggalPinjam,
        tanggalKembali: tanggalKembali,
      );
      emit(LoanState(
        loans: [loan, ...state.loans],
        message: 'Buku berhasil dipinjam 📖',
      ));
      return true;
    } on ApiException catch (e) {
      emit(LoanState(loans: state.loans, message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> returnLoan(int id) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      final updated = await api.returnLoan(id);
      emit(LoanState(
        loans: _replaceLoan(updated),
        message: 'Buku telah dikembalikan ✅',
      ));
      return true;
    } on ApiException catch (e) {
      // Contoh: 403 Forbidden jika bukan peminjamnya
      emit(LoanState(loans: state.loans, message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> deleteLoan(int id) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      await api.deleteLoan(id);
      emit(LoanState(
        loans: state.loans.where((l) => l.id != id).toList(),
        message: 'Data peminjaman berhasil dihapus 🗑️',
      ));
      return true;
    } on ApiException catch (e) {
      // Contoh: 403 Forbidden jika bukan peminjamnya
      emit(LoanState(loans: state.loans, message: e.message, isError: true));
      return false;
    }
  }

  void clearLoans() {
    emit(const LoanState());
  }

  List<Loan> _replaceLoan(Loan updated) {
    return state.loans.map((l) => l.id == updated.id ? updated : l).toList();
  }
}
