import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/status_badge.dart';
import '../widgets/payment_method_selector.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _atmController = TextEditingController();
  final _ewalletPhoneController =
      TextEditingController(text: '0812-3456-7890');

  DuesPaymentMethod _method = DuesPaymentMethod.qris;
  String _selectedBank = 'BCA';
  String _selectedWallet = 'GoPay';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resident = context.read<AppStore>().currentResident;
      if (resident != null) {
        _ewalletPhoneController.text = resident.phone;
      }
    });
  }

  @override
  void dispose() {
    _atmController.dispose();
    _ewalletPhoneController.dispose();
    super.dispose();
  }

  String get _resolvedMethodLabel {
    switch (_method) {
      case DuesPaymentMethod.atmCard:
        return 'Kartu ATM';
      case DuesPaymentMethod.eBank:
        return 'E-Bank $_selectedBank';
      case DuesPaymentMethod.eWallet:
        return _selectedWallet;
      case DuesPaymentMethod.qris:
        return 'QRIS';
    }
  }

  Future<void> _submitPayment() async {
    if (_method == DuesPaymentMethod.atmCard ||
        _method == DuesPaymentMethod.eWallet) {
      if (!(_formKey.currentState?.validate() ?? true)) return;
    }

    final store = context.read<AppStore>();
    final resident = store.currentResident;
    if (resident == null) return;

    setState(() => _isProcessing = true);

    final tx = await store.recordDuesPayment(
      residentId: resident.id,
      amount: AppConstants.monthlyDuesAmount,
      monthKey: AppConstants.currentMonthKey,
      monthLabel: AppConstants.currentMonthLabel,
      paymentMethod: _resolvedMethodLabel,
    );

    if (!mounted) return;
    setState(() => _isProcessing = false);

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.residentPaymentSuccess,
      arguments: tx,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final resident = store.currentResident;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('Bayar Iuran'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ringkasan Tagihan Warga
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Iuran Desember 2026',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            StatusBadge(
                              label: 'Belum Dibayar',
                              variant: BadgeVariant.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          CurrencyFormatter.format(
                              AppConstants.monthlyDuesAmount),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Atas nama ${resident?.name ?? 'Budi Santoso'}, ${resident?.fullAddress ?? 'Blok A No. 3'}. Batas pembayaran 15 Desember.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pemilihan Metode Pembayaran
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Pilih cara pembayaran iuran kas Anda.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        PaymentMethodSelector(
                          selectedMethod: _method,
                          onSelect: (m) => setState(() => _method = m),
                        ),
                        const SizedBox(height: 8),
                        const Divider(),
                        const SizedBox(height: 14),
                        _buildMethodDetailPanel(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rincian Pembayaran
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Rincian Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Iuran kas Desember 2026'),
                            Text(CurrencyFormatter.format(
                                AppConstants.monthlyDuesAmount)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Biaya layanan'),
                            Text('Rp 0'),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(
                                  AppConstants.monthlyDuesAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                color: AppColors.tealDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        AppButton(
                          label:
                              'Bayar ${CurrencyFormatter.format(AppConstants.monthlyDuesAmount)}',
                          expand: true,
                          isLoading: _isProcessing,
                          onPressed: _submitPayment,
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          label: 'Kembali',
                          isOutlined: true,
                          expand: true,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodDetailPanel() {
    switch (_method) {
      case DuesPaymentMethod.atmCard:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Kartu ATM',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Nomor Kartu ATM',
              hintText: '0000 0000 0000 0000',
              controller: _atmController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
              validator: AppValidators.atmCardNumber,
            ),
            const SizedBox(height: 8),
            const Text(
              'PIN diminta pada langkah verifikasi. Data kartu tidak disimpan.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        );

      case DuesPaymentMethod.eBank:
        const banks = ['BCA', 'BNI', 'BRI', 'Mandiri'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail E-Bank',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pilih Bank',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: banks.map((bank) {
                final selected = _selectedBank == bank;
                return ChoiceChip(
                  label: Text(bank),
                  selected: selected,
                  selectedColor: AppColors.tealSoft,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.tealDark : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _selectedBank = bank),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            const Text(
              'Anda akan diarahkan ke aplikasi atau situs bank pilihan.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
        );

      case DuesPaymentMethod.eWallet:
        const wallets = ['GoPay', 'OVO', 'DANA', 'ShopeePay'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail E-Wallet',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pilih Dompet Digital',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: wallets.map((w) {
                final selected = _selectedWallet == w;
                return ChoiceChip(
                  label: Text(w),
                  selected: selected,
                  selectedColor: AppColors.tealSoft,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.tealDark : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _selectedWallet = w),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Nomor HP Terdaftar',
              hintText: '0812-3456-7890',
              controller: _ewalletPhoneController,
              keyboardType: TextInputType.phone,
              validator: AppValidators.phoneNumber,
            ),
          ],
        );

      case DuesPaymentMethod.qris:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Detail QRIS',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: QrImageView(
                data: 'RUKUNQ-QRIS-RT05RW03-202612-50000',
                version: QrVersions.auto,
                size: 165,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pindai kode QR dengan aplikasi bank atau e-wallet apa pun.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            const Text(
              'RukunQ RT 05/RW 03 • berlaku 15 menit',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.tealDark,
              ),
            ),
          ],
        );
    }
  }
}