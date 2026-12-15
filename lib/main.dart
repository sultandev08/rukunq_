import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'services/api_external_services.dart';
import 'services/api_service.dart';
import 'services/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final apiService = ApiService();
  final store = AppStore(
    apiService: apiService,
    otpService: ApiOtpService(apiService),
    paymentGatewayService: ApiPaymentGatewayService(apiService),
    whatsAppService: ApiWhatsAppService(apiService),
  );

  runApp(
    ChangeNotifierProvider<AppStore>.value(
      value: store,
      child: const RukunQApp(),
    ),
  );
}