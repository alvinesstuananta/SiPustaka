import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/loan_state.dart';
import '../models/loan.dart';
import '../widgets/info_view.dart';
import '../widgets/loan_card.dart';

// =========================================================
// HALAMAN PEMINJAMAN SAYA (/api/loans)
// =========================================================

class LoansPage extends StatefulWidget {
  final VoidCallback onLoginTap;

  const LoansPage({super.key, required this.onLoginTap});

  @override
  State<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<LoansPage> {
  bool _mineOnly = true;

  Future<void> _returnLoan(Loan loan) async {
    final success = await context.read<LoanCubit>().returnLoan(loan.id);
    if (success && mounted) {
      await context.read<BookCubit>().loadBooks();
    }
  }

  Future<void> _confirmDelete(Loan loan) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.danger,
          size: 48,
        ),
        title: const Text('Hapus Peminjaman?'),
        content: Text(
          'Data peminjaman "${loan.book?.judul ?? 'Buku #${loan.bookId}'}" akan dihapus.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;

    final success = await context.read<LoanCubit>().deleteLoan(loan.id);
    if (success && mounted) {
      await context.read<BookCubit>().loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (!authState.isLoggedIn) {
          return InfoView(
            icon: Icons.lock_outline_rounded,
            title: 'Login Diperlukan',
            subtitle:
                'Silakan login untuk meminjam buku, mengubah status pengembalian, atau menghapus peminjaman.',
            buttonText: 'Login Sekarang',
            buttonIcon: Icons.login_rounded,
            onPressed: widget.onLoginTap,
          );
        }

        final userId = authState.user!.id;

        return BlocBuilder<LoanCubit, LoanState>(
          builder: (context, state) {
            if (state.isLoading && state.loans.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorText != null && state.loans.isEmpty) {
              return InfoView(
                icon: Icons.cloud_off_rounded,
                title: 'Oops, gagal terhubung',
                subtitle: state.errorText!,
                buttonText: 'Coba Lagi',
                onPressed: context.read<LoanCubit>().loadLoans,
              );
            }

            final filteredLoans = _mineOnly
                ? state.loans.where((l) => l.userId == userId).toList()
                : state.loans;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Row(
                    children: [
                      const Text(
                        'Daftar Peminjaman',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      ChoiceChip(
                        label: const Text('Milik Saya'),
                        selected: _mineOnly,
                        onSelected: (_) => setState(() => _mineOnly = true),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: !_mineOnly,
                        onSelected: (_) => setState(() => _mineOnly = false),
                      ),
                    ],
                  ),
                ),
                if (state.isSaving) const LinearProgressIndicator(),
                Expanded(
                  child: filteredLoans.isEmpty
                      ? RefreshIndicator(
                          onRefresh: context.read<LoanCubit>().loadLoans,
                          child: ListView(
                            children: const [
                              SizedBox(height: 36),
                              InfoView(
                                icon: Icons.bookmark_border_rounded,
                                title: 'Belum ada peminjaman',
                                subtitle:
                                    'Buka detail buku di katalog lalu ketuk Pinjam Buku untuk mulai meminjam 📖',
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: context.read<LoanCubit>().loadLoans,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                            itemCount: filteredLoans.length,
                            itemBuilder: (context, index) {
                              final loan = filteredLoans[index];
                              return LoanCard(
                                loan: loan,
                                isMine: loan.userId == userId,
                                isSaving: state.isSaving,
                                onReturnTap: () => _returnLoan(loan),
                                onDeleteTap: () => _confirmDelete(loan),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
