/// Kontrak layanan eksternal.
/// Ganti implementasi Mock di `mock_external_services.dart` dengan
/// integrasi REST API / Firebase / Payment Gateway / WhatsApp API saat produksi.

abstract class OtpService {
  Future<String> sendOtp(String targetContact);
  Future<bool> verifyOtp(String targetContact, String code);
}

class PaymentGatewayResult {
  final bool success;
  final String referenceNumber;
  final String message;
  final bool isSimulated;

  const PaymentGatewayResult({
    required this.success,
    required this.referenceNumber,
    required this.message,
    this.isSimulated = true,
  });
}

abstract class PaymentGatewayService {
  Future<PaymentGatewayResult> processPayment({
    required String residentId,
    required int amount,
    required String methodLabel,
  });
}

class WhatsAppDispatchResult {
  final bool success;
  final int recipientCount;
  final String message;
  final bool isSimulated;

  const WhatsAppDispatchResult({
    required this.success,
    required this.recipientCount,
    required this.message,
    this.isSimulated = true,
  });
}

abstract class WhatsAppService {
  Future<WhatsAppDispatchResult> sendBulkDuesReminder({
    required List<String> phoneNumbers,
    required String monthLabel,
  });

  Future<WhatsAppDispatchResult> sendSupportMessage({
    required String senderName,
    required String senderPhone,
    required String category,
    required String content,
  });
}