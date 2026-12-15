import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class ContactAdminPage extends StatefulWidget {
  const ContactAdminPage({super.key});

  @override
  State<ContactAdminPage> createState() => _ContactAdminPageState();
}

class _ContactAdminPageState extends State<ContactAdminPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCategory = AppConstants.contactCategories.first;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AppStore>().currentUser;
      if (user != null) {
        _nameController.text = user.name;
        _phoneController.text = user.phone;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);

    await context.read<AppStore>().whatsAppService.sendSupportMessage(
          senderName: _nameController.text.trim(),
          senderPhone: _phoneController.text.trim(),
          category: _selectedCategory,
          content: _messageController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isSending = false);
    Navigator.pushNamed(context, AppRoutes.messageSent);
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AppStore>().currentUser != null;

    return AuthLayout(
      maxFormWidth: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hubungi Pengurus RT',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ada kendala akun atau butuh bantuan? Hubungi kami langsung atau kirim pesan lewat formulir.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 14),
                _ContactInfoRow(
                  label: 'Ketua RT 05',
                  value: AppConstants.ketuaRtName,
                ),
                const SizedBox(height: 10),
                _ContactInfoRow(
                  label: 'WhatsApp',
                  value: AppConstants.rtWhatsApp,
                ),
                const SizedBox(height: 10),
                _ContactInfoRow(
                  label: 'Sekretariat',
                  value: AppConstants.secretariatAddress,
                ),
                const SizedBox(height: 10),
                _ContactInfoRow(
                  label: 'Jam pelayanan',
                  value: AppConstants.serviceHours,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Chat via WhatsApp',
                  isOutlined: true,
                  expand: true,
                  icon: Icons.chat_outlined,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Simulasi membuka WhatsApp ke ${AppConstants.rtWhatsApp} (${AppConstants.ketuaRtName}).',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(22),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Kirim Pesan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Nama Warga',
                    hintText: 'Nama lengkap Anda',
                    controller: _nameController,
                    validator: (v) =>
                        AppValidators.requiredField(v, 'Nama warga'),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Nomor HP',
                    hintText: '0812-xxxx-xxxx',
                    controller: _phoneController,
                    validator: AppValidators.phoneNumber,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Kategori Pesan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    items: AppConstants.contactCategories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Isi Pesan',
                    hintText: 'Tulis kendala atau pertanyaan Anda...',
                    controller: _messageController,
                    maxLines: 3,
                    validator: (v) =>
                        AppValidators.requiredField(v, 'Isi pesan'),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Kirim Pesan',
                    expand: true,
                    isLoading: _isSending,
                    onPressed: _sendMessage,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        isLoggedIn ? 'Kembali' : 'Kembali ke Login',
                        style: const TextStyle(
                          color: AppColors.navyDark,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _ContactInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}