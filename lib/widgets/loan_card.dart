import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';

/// Kartu untuk menampilkan satu riwayat peminjaman buku.
class LoanCard extends StatelessWidget {
  final Loan loan;
  final bool isMine;
  final bool isSaving;
  final VoidCallback onReturnTap;
  final VoidCallback onDeleteTap;

  const LoanCard({
    super.key,
    required this.loan,
    required this.isMine,
    required this.isSaving,
    required this.onReturnTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final returned = loan.isReturned;
    final statusColor = returned ? AppColors.success : AppColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul buku + badge status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.book?.judul ?? 'Buku #${loan.bookId}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isMine
                          ? 'Peminjam: Saya'
                          : 'Peminjam: ${loan.user?.name ?? 'User #${loan.userId}'}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isMine ? AppColors.primary : AppColors.textGrey,
                        fontWeight:
                            isMine ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  loan.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),

          // Tanggal pinjam & kembali
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppColors.textGrey,
              ),
              const SizedBox(width: 6),
              Text(
                'Pinjam: ${formatTanggalPendek(loan.tanggalPinjam)}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.event_available_rounded,
                size: 14,
                color: AppColors.textGrey,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Kembali: ${formatTanggalPendek(loan.tanggalKembali)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tombol aksi: Kembalikan & Hapus
          Row(
            children: [
              if (!returned) ...[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isSaving ? null : onReturnTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.assignment_return_rounded, size: 18),
                    label: const Text('Kembalikan'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSaving ? null : onDeleteTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
