import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/utils/validators.dart';
import '../../../models/resident_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import 'payment_recorded_page.dart';

class InputPaymentPage extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const InputPaymentPage({super.key, required this.onNavigateTab});

  @override
  State<InputPaymentPage> createState() => _InputPaymentPageState();
}

class _InputPaymentPageState extends State<InputPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '50000');
  final _noteController =
      TextEditingController(text: 'Iuran kas bulanan, dibayar tunai');

  String? _selectedResidentId;
  String _selectedMonthLabel = AppConstants.currentMonthLabel;
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedResidentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih nama warga terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final store = context.read<AppStore>();
    final digits = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(digits) ?? AppConstants.monthlyDuesAmount;

    final tx = await store.recordDuesPayment(
      residentId: _selectedResidentId!,
      amount: amount,
      monthKey: AppConstants.currentMonthKey,
      monthLabel: _selectedMonthLabel,
      paymentMethod: 'Tunai',
      customNote: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentRecordedPage(
          transaction: tx,
          updatedCashBalance: store.currentCashBalance,
          onInputAnother: () {
            Navigator.pop(context);
            setState(() {
              _selectedResidentId = null;
              _amountController.text = '50000';
              _noteController.text = 'Iuran kas bulanan, dibayar tunai';
            });
          },
          onViewCashBalance: () {
            Navigator.pop(context);
            widget.onNavigateTab(1);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isDesktop = ResponsiveBreakpoints.isDesktop(context);
    final isMobile = ResponsiveBreakpoints.isMobile(context);

    final unpaidResidents = store.unpaidResidentsDecember;
    final allResidents = store.residents;

    if (_selectedResidentId != null &&
        !allResidents.any((r) => r.id == _selectedResidentId)) {
      _selectedResidentId = null;
    }

    final effectiveSelectedId = _selectedResidentId ??
        (unpaidResidents.isNotEmpty
            ? unpaidResidents.first.id
            : (allResidents.isNotEmpty ? allResidents.first.id : null));
    _selectedResidentId = effectiveSelectedId;

    final formCard = AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Data Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nama Warga',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: effectiveSelectedId,
              isExpanded: true,
              items: allResidents.map((Resident r) {
                return DropdownMenuItem<String>(
                  value: r.id,
                  child: Text(
                    r.displayLabel,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedResidentId = val),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Nominal (Rp)',
              hintText: '50000',
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: AppValidators.positiveAmount,
            ),
            const SizedBox(height: 14),
            const Text(
              'Bulan Iuran',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedMonthLabel,
              items: const [
                DropdownMenuItem(
                  value: 'Desember 2026',
                  child: Text('Desember 2026'),
                ),
                DropdownMenuItem(
                  value: 'Januari 2027',
                  child: Text('Januari 2027'),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedMonthLabel = val);
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Keterangan',
              hintText: 'Iuran kas bulanan, dibayar tunai',
              controller: _noteController,
            ),
            const SizedBox(height: 14),
            const AppTextField(
              label: 'Tanggal Pembayaran',
              controller: null,
              hintText: AppConstants.currentShortDateLabel,
              readOnly: true,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                AppButton(
                  label: 'Simpan Pembayaran',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isSaving,
                  onPressed: _submitPayment,
                ),
                AppButton(
                  label: 'Batal',
                  isOutlined: true,
                  onPressed: () => widget.onNavigateTab(0),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final unpaidCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Belum Membayar Desember',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              StatusBadge(
                label: '${unpaidResidents.length} KK',
                variant: BadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Klik nama warga di bawah untuk memilih langsung pada formulir.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Divider(),
          if (unpaidResidents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Seluruh warga telah melunasi iuran bulan ini.',
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...unpaidResidents.take(8).map((r) {
              final isSelected = r.id == _selectedResidentId;
              return InkWell(
                onTap: () => setState(() => _selectedResidentId = r.id),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.tealSoft : Colors.transparent,
                    border: const Border(
                      bottom: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        r.name,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        r.fullAddress,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Input Pembayaran Kas',
            subtitle: 'Catat iuran kas warga yang sudah membayar',
          ),
          const SizedBox(height: 20),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: formCard),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: unpaidCard),
              ],
            )
          else ...[
            formCard,
            const SizedBox(height: 16),
            unpaidCard,
          ],
        ],
      ),
    );
  }
} 