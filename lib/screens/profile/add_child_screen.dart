import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/balita.dart';
import '../../services/balita_service.dart';
import 'widgets/dot_pattern_painter.dart';
import 'widgets/profile_header.dart';

class AddChildScreen extends StatefulWidget {
  final BalitaService service;
  final Balita? child;
  const AddChildScreen({super.key, required this.service, this.child});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _nik;
  DateTime? _birthDate;
  String? _gender;
  bool _saving = false;

  static const Color _primary = Color(0xFFA8224A);
  static const Color _surface = Color(0xFFFFFDF9);
  static const Color _surfaceContainer = Color(0xFFFFFFFF);
  static const Color _onSurface = Color(0xFF1F1A1C);
  static const Color _onSurfaceVariant = Color(0xFF6B5E62);
  static const Color _outline = Color(0xFF8E7F84);
  static const Color _outlineVariant = Color(0xFFE6DFDC);
  static const Color _errorColor = Color(0xFFBA1A1A);

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.child?.nama ?? '');
    _nik = TextEditingController(text: widget.child?.nik ?? '');
    final existingGender = widget.child?.jenisKelamin;
    _gender = (existingGender == 'Laki-laki' || existingGender == 'Perempuan')
        ? existingGender
        : null;
    _birthDate = widget.child == null
        ? null
        : DateTime.tryParse(widget.child!.tanggalLahir);
  }

  @override
  void dispose() {
    _name.dispose();
    _nik.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal lahir wajib diisi.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.service.saveChild(
        id: widget.child?.id,
        nama: _name.text,
        nik: _nik.text,
        tanggalLahir: _formatDate(_birthDate!),
        jenisKelamin: _gender!,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _modernInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 16, color: _onSurfaceVariant),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.child != null;

    return Scaffold(
      backgroundColor: _surface,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: DotPatternPainter()),
          ),
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeader(
                  badge: isEdit ? 'Ubah Data' : 'Tambah Anak',
                  title: isEdit ? 'Perbarui Data Anak' : 'Tambah Anak',
                  highlight: 'Data Si Kecil',
                  description: 'Lengkapi informasi anak untuk pantauan tumbuh kembang dan MPASI.',
                  showBackButton: true,
                ),

                // Form Content
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.22, 0.5],
                      colors: [
                        Color(0xB8F7E5EA),
                        Color(0x38F7E5EA),
                        Color(0x00FFFDF9),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // White Form Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _surfaceContainer,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: _outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Nama Anak
                              const Text(
                                'Nama Anak',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _name,
                                maxLength: 60,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: _onSurface,
                                ),
                                decoration: _modernInputDecoration('Nama Anak')
                                    .copyWith(
                                      counterStyle: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        color: _onSurfaceVariant,
                                      ),
                                    ),
                                validator: (value) =>
                                    (value?.trim().length ?? 0) < 3
                                    ? 'Nama minimal 3 karakter.'
                                    : null,
                              ),

                              const SizedBox(height: 16),

                              // NIK (opsional)
                              const Text(
                                'NIK (opsional)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _nik,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(16),
                                ],
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: _onSurface,
                                ),
                                decoration: _modernInputDecoration(
                                  'NIK (opsional)',
                                ),
                                validator: (value) =>
                                    value != null &&
                                        value.isNotEmpty &&
                                        value.length != 16
                                    ? 'NIK harus 16 digit.'
                                    : null,
                              ),

                              const SizedBox(height: 16),

                              // Jenis Kelamin
                              const Text(
                                'Jenis Kelamin',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                initialValue: _gender,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _onSurfaceVariant,
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: _onSurface,
                                ),
                                decoration: _modernInputDecoration(
                                  'Jenis Kelamin',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Laki-laki',
                                    child: Text('Laki-laki'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Perempuan',
                                    child: Text('Perempuan'),
                                  ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _gender = value),
                                validator: (value) => value == null
                                    ? 'Pilih jenis kelamin.'
                                    : null,
                              ),

                              const SizedBox(height: 20),

                              // Tanggal Lahir
                              const Text(
                                'Tanggal Lahir',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: _onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _pickDate,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _primary,
                                    backgroundColor: _surface,
                                    side: const BorderSide(color: _outline),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 24,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                    color: _primary,
                                  ),
                                  label: Text(
                                    _birthDate == null
                                        ? 'Pilih Tanggal Lahir'
                                        : 'Tanggal Lahir: ${_formatDate(_birthDate!)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Primary Submit CTA
                        ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0x80A8224A),
                            elevation: 6,
                            shadowColor: const Color(0x38A8224A),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 24,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Simpan Data Anak',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
