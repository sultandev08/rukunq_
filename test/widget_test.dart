import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:rukunq/app/app.dart';
import 'package:rukunq/services/api_service.dart';
import 'package:rukunq/services/app_store.dart';
import 'package:rukunq/services/mock_external_services.dart';

void main() {
  test('Inisialisasi AppStore dan metrik awal RT 05/RW 03', () {
    final store = AppStore(
      apiService: ApiService(),
      otpService: MockOtpService(),
      paymentGatewayService: MockPaymentGatewayService(),
      whatsAppService: MockWhatsAppService(),
    );

    expect(store.totalHouseholds, 52);
    expect(store.paidResidentsDecember.length, 38);
    expect(store.unpaidResidentsDecember.length, 14);
    expect(store.currentCashBalance, 18450000);
  });

  testWidgets('Halaman Login RukunQ tampil dengan benar',
      (WidgetTester tester) async {
    final store = AppStore(
      apiService: ApiService(),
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
  });
}