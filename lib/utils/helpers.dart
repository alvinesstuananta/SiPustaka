import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_theme.dart';

// =========================================================
// FUNGSI BANTUAN SIPUSTAKA
// =========================================================

/// Kunci global agar SnackBar bisa ditampilkan dari mana saja.
final messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Menampilkan pesan di bagian bawah layar.
/// Hijau untuk sukses, merah untuk error.
void showMessage(String text, {bool isError = false}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}

// ---------------------------------------------------------
// VALIDASI SAMPUL BUKU
// ---------------------------------------------------------

/// Ekstensi sampul yang boleh diunggah (sama dengan validasi Laravel: jpg, jpeg, png)
const allowedCoverExtensions = ['jpg', 'jpeg', 'png'];

/// Batas ukuran sampul: 2 MB
const maxFileSize = 2 * 1024 * 1024;

/// Mengambil ekstensi file, contoh: "cover.PNG" -> "png"
String fileExtension(String fileName) {
  if (!fileName.contains('.')) return '';
  return fileName.split('.').last.toLowerCase();
}

/// Apakah format sampul diizinkan?
bool isAllowedCover(String fileName) {
  return allowedCoverExtensions.contains(fileExtension(fileName));
}

/// Membuka URL sampul di browser / aplikasi lain
Future<void> openUrl(String url) async {
  final success = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!success) showMessage('Tidak bisa membuka sampul', isError: true);
}

// ---------------------------------------------------------
// TANGGAL
// ---------------------------------------------------------

const _bulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Mengubah DateTime menjadi teks, contoh: "19 Des 2026, 10:00"
String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  final jam = date.hour.toString().padLeft(2, '0');
  final menit = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${_bulanSingkat[date.month - 1]} ${date.year}, $jam:$menit';
}

/// Mengubah tanggal YYYY-MM-DD menjadi teks pendek, contoh: "19 Des 2026"
String formatTanggalPendek(String? rawDate) {
  if (rawDate == null || rawDate.trim().isEmpty) return '-';
  final parsed = DateTime.tryParse(rawDate)?.toLocal();
  if (parsed == null) return rawDate;
  return '${parsed.day} ${_bulanSingkat[parsed.month - 1]} ${parsed.year}';
}
