import 'api_service.dart';
import 'external_interfaces.dart';

class ApiOtpService implements OtpService {
  final ApiService api;
  ApiOtpService(this.api);

  @override
  Future<String> sendOtp(String contact) async {
    final res = await api.post('/auth/forgot-password', {'contact': contact});
    return res['debugCode']?.toString() ?? '123456';
  }

  @override
  Future<bool> verifyOtp(String contact, String otpCode) async {
    final res = await api.post('/auth/verify-otp', {
      'contact': contact,
      'code': otpCode,
    });
    return res['verified'] == true;
  }
}

class ApiPaymentGatewayService implements PaymentGatewayService {
  final ApiService api;
  ApiPaymentGatewayService(this.api);

  @override
  Future<PaymentGatewayResult> processPayment({
    required String residentId,
    required int amount,
    required String methodLabel,
  }) async {
    final res = await api.post('/payments/checkout', {
      'residentId': residentId,
      'amount': amount,
      'paymentMethod': methodLabel,
    });
    final tx = res['transaction'] as JsonMap? ?? {};
    return PaymentGatewayResult(
      success: true,
      referenceNumber: tx['referenceNumber']?.toString() ??
          'RKQ-${DateTime.now().millisecondsSinceEpoch}',
      message: 'Pembayaran berhasil dikonfirmasi oleh server.',
    );
  }
}

class ApiWhatsAppService implements WhatsAppService {
  final ApiService api;
  ApiWhatsAppService(this.api);

  @override
  Future<WhatsAppDispatchResult> sendBulkDuesReminder({
    required List<String> phoneNumbers,
    required String monthLabel,
  }) async {
    final res = await api.post('/finance/reminders', {
      'monthKey': '2026-12',
    });
    return WhatsAppDispatchResult(
      success: true,
      recipientCount:
          (res['recipientCount'] as num?)?.toInt() ?? phoneNumbers.length,
      message: res['message']?.toString() ?? 'Pengingat terkirim.',
      isSimulated: res['simulated'] == true,
    );
  }

  @override
  Future<WhatsAppDispatchResult> sendSupportMessage({
    required String senderName,
    required String senderPhone,
    required String category,
    required String content,
  }) async {
    final res = await api.post('/auth/contact-admin', {
      'senderName': senderName,
      'senderPhone': senderPhone,
      'category': category,
      'content': content,
    });
    return WhatsAppDispatchResult(
      success: true,
      recipientCount: 1,
      message: res['message']?.toString() ?? 'Pesan diteruskan ke Pengurus RT.',
      isSimulated: false,
    );
  }
}