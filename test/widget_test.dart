import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:rukunq/app/app.dart';
import 'package:rukunq/core/constants/app_constants.dart';
import 'package:rukunq/services/app_store.dart';
import 'package:rukunq/services/mock_external_services.dart';

void main() {
  test('Rekonsiliasi saldo kas dan konsistensi pembayaran iuran warga',
      () async {
    final store = AppStore(
      otpService: MockOtpService(),
      paymentGatewayService: MockPaymentGatewayService(),
      whatsAppService: MockWhatsAppService(),
    );

    // 1. Verifikasi kondisi awal sesuai PDF (52 KK, 38 lunas, 14 belum bayar, saldo Rp 18.450.000)
    expect(store.totalHouseholds, 52);
    expect(store.paidResidentsDecember.length, 38);
    expect(store.unpaidResidentsDecember.length, 14);
    expect(store.decemberIncome, 1900000);
    expect(store.decemberExpense, 750000);
    expect(store.currentCashBalance, 18450000);
    expect(store.totalAnnualIncome, 29050000);
    expect(store.totalAnnualExpense, 12100000);

    // 2. Simulasi pembayaran iuran Budi Santoso (res-03) sebesar Rp 50.000
    await store.recordDuesPayment(
      residentId: 'res-03',
      amount: AppConstants.monthlyDuesAmount,
      monthKey: AppConstants.currentMonthKey,
      monthLabel: AppConstants.currentMonthLabel,
      paymentMethod: 'QRIS',
    );

    // 3. Verifikasi seluruh metrik ter-update konsisten
    final budi = store.residents.firstWhere((r) => r.id == 'res-03');
    expect(budi.isPaidForMonth(AppConstants.currentMonthKey), isTrue);
    expect(store.paidResidentsDecember.length, 39);
    expect(store.unpaidResidentsDecember.length, 13);
    expect(store.decemberIncome, 1950000);
    expect(store.currentCashBalance, 18500000);
  });

  testWidgets('Halaman Login RukunQ tampil dan mendukung demo login warga',
      (WidgetTester tester) async {
    final store = AppStore(
      otpService: MockOtpService(),
      paymentGatewayService: MockPaymentGatewayService(),
      whatsAppService: MockWhatsAppService(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(
        value: store,
        child: const RukunQApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke RukunQ'), findsOneWidget);
    expect(find.text('Masuk sebagai Warga (demo)'), findsOneWidget);

    await tester.tap(find.text('Masuk sebagai Warga (demo)'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Budi Santoso'), findsOneWidget);
  });
}