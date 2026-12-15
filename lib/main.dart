import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'services/app_store.dart';
import 'services/mock_external_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final otpService = MockOtpService();
  final paymentGatewayService = MockPaymentGatewayService();
  final whatsAppService = MockWhatsAppService();

  runApp(
    ChangeNotifierProvider<AppStore>(
      create: (_) => AppStore(
        otpService: otpService,
        paymentGatewayService: paymentGatewayService,
        whatsAppService: whatsAppService,
      ),
      child: const RukunQApp(),
    ),
  );
}