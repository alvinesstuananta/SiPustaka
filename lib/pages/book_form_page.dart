import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/gradient_button.dart';

// =========================================================
// HALAMAN FORM TAMBAH & UBAH BUKU
// =========================================================

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _penulisController;
  late final TextEditingController _penerbitController;
  late final TextEditingController _tahunController;
  late final TextEditingController _stokController;

  UploadFile? _newCover;
  bool _removeOldCover = false;

  bool get isEdit => widget.book != null;

  bool get _showOldCover =>
      isEdit && widget.book!.hasCover && !_removeOldCover && _newCover == null;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.book?.judul ?? '');
    _penulisController =
        TextEditingController(text: widget.book?.penulis ?? '');
    _penerbitController =
        TextEditingController(text: widget.book?.penerbit ?? '');
    _tahunController = TextEditingController(
      text: widget.book != null ? '${widget.book!.tahunTerbit}' : '',
    );
    _stokController = TextEditingController(
      text: widget.book != null ? '${widget.book!.stok}' : '',
    );
  }

  @override
  void dispose() {
    _judulController.dispose();
    _penulisController.dispose();
    _penerbitController.dispose();
    _tahunController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  /// Memilih sampul buku (khusus jpg, jpeg, png, maksimal 2 MB).
  Future<void> _pickCover() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null) return;

    if (!isAllowedCover(picked.name)) {
      showMessage('Format sampul harus jpg, jpeg, atau png', isError: true);
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxFileSize) {
      showMessage('Ukuran sampul maksimal 2 MB', isError: true);
      return;
    }

    setState(() {
      _newCover = UploadFile(name: picked.name, bytes: bytes);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final judul = _judulController.text.trim();
    final penulis = _penulisController.text.trim();
    final penerbit = _penerbitController.text.trim();
    final tahun = _tahunController.text.trim();
    final stok = _stokController.text.trim();
    final bookCubit = context.read<BookCubit>();

    final bool success;
    if (isEdit) {
      success = await bookCubit.updateBook(
        widget.book!.id,
        judul,
        penulis,
        penerbit,
        tahun,
        stok,
        cover: _newCover,
        removeCover: _removeOldCover && _newCover == null,
      );
    } else {
      success = await bookCubit.createBook(
        judul,
        penulis,
        penerbit,
        tahun,
        stok,
        cover: _newCover,
      );
    }

    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Buku' : 'Tambah Buku Baru'),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    AppTextField(
                      controller: _judulController,
                      label: 'Judul Buku',
                      icon: Icons.title_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Judul buku wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _penulisController,
                      label: 'Penulis',
                      icon: Icons.person_outline_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Penulis wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _penerbitController,
                      label: 'Penerbit',
                      icon: Icons.business_rounded,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Penerbit wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _tahunController,
                            label: 'Tahun Terbit',
                            icon: Icons.calendar_today_rounded,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Tahun wajib diisi';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _stokController,
                            label: 'Stok',
                            icon: Icons.inventory_2_outlined,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Stok wajib diisi';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCoverCard(),
              const SizedBox(height: 28),
              BlocBuilder<BookCubit, BookState>(
                builder: (context, state) {
                  return GradientButton(
                    text: isEdit ? 'Simpan Perubahan' : 'Simpan Buku',
                    icon: isEdit ? Icons.save_rounded : Icons.add_box_rounded,
                    isLoading: state.isSaving,
                    onPressed: _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverCard() {
    final hasCover = _newCover != null || _showOldCover;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.image_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Sampul Buku (opsional)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_newCover != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                _newCover!.bytes,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
            _CoverTile(
              name: _newCover!.name,
              subtitle: '${_newCover!.sizeText} • sampul baru',
              tooltip: 'Batal pilih',
              icon: Icons.close_rounded,
              onRemove: () => setState(() => _newCover = null),
            ),
          ] else if (_showOldCover) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.book!.imageUrl,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 100,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _CoverTile(
              name: widget.book!.coverName ?? 'Sampul saat ini',
              subtitle: 'Sampul tersimpan di server',
              tooltip: 'Hapus sampul',
              icon: Icons.delete_outline_rounded,
              onRemove: () => setState(() => _removeOldCover = true),
            ),
          ],

          if (hasCover) const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: _pickCover,
            icon: Icon(
              hasCover ? Icons.swap_horiz_rounded : Icons.cloud_upload_outlined,
            ),
            label: Text(hasCover ? 'Ganti Sampul' : 'Pilih Sampul'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.5),
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Format: jpg, jpeg, png • maksimal 2 MB',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _CoverTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String tooltip;
  final IconData icon;
  final VoidCallback onRemove;

  const _CoverTile({
    required this.name,
    required this.subtitle,
    required this.tooltip,
    required this.icon,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: tooltip,
            icon: Icon(icon, color: AppColors.danger),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
