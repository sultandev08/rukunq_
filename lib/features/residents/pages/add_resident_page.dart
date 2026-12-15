import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

class AddResidentPage extends StatefulWidget {
  const AddResidentPage({super.key});

  @override
  State<AddResidentPage> createState() => _AddResidentPageState();
}

class _AddResidentPageState extends State<AddResidentPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _houseController = TextEditingController();
  final _phoneController = TextEditingController();
  final _membersController = TextEditingController(text: '3');
  String _selectedBlock = AppConstants.availableBlocks.first;

  @override
  void dispose() {
    _nameController.dispose();
    _houseController.dispose();
    _phoneController.dispose();
    _membersController.dispose();
    super.dispose();
  }

  void _saveResident() {
    if (!_formKey.currentState!.validate()) return;
    final members = int.tryParse(_membersController.text.trim()) ?? 3;

    context.read<AppStore>().addResident(
          name: _nameController.text,
          block: _selectedBlock,
          houseNumber: _houseController.text,
          phone: _phoneController.text,
          familyMembers: members,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kepala keluarga ${_nameController.text.trim()} berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('Tambah Warga'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Tambah Warga',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Daftarkan kepala keluarga baru ke RukunQ',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'Nama Kepala Keluarga',
                      hintText: 'Contoh: Bambang Setiawan',
                      controller: _nameController,
                      validator: (v) => AppValidators.requiredField(
                          v, 'Nama kepala keluarga'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Blok',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedBlock,
                                items: AppConstants.availableBlocks
                                    .map(
                                      (b) => DropdownMenuItem(
                                        value: b,
                                        child: Text(b),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedBlock = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Nomor Rumah',
                            hintText: 'Contoh: 8',
                            controller: _houseController,
                            validator: (v) =>
                                AppValidators.requiredField(v, 'Nomor rumah'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Nomor HP (WhatsApp)',
                      hintText: '0812-0000-0000',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: AppValidators.phoneNumber,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Jumlah Anggota Keluarga (Jiwa)',
                      hintText: 'Contoh: 4',
                      controller: _membersController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          AppValidators.requiredField(v, 'Jumlah anggota'),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        AppButton(
                          label: 'Simpan Warga',
                          icon: Icons.save_outlined,
                          onPressed: _saveResident,
                        ),
                        AppButton(
                          label: 'Batal',
                          isOutlined: true,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}