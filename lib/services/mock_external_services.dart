import 'external_interfaces.dart';

class MockOtpService implements OtpService {
  String _lastGeneratedCode = '482910';

  String get debugOtpCode => _lastGeneratedCode;

  @override
  Future<String> sendOtp(String targetContact) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _lastGeneratedCode = '482910';
    return _lastGeneratedCode;
  }

  @override
  Future<bool> verifyOtp(String targetContact, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return code.trim().length == 6 && RegExp(r'^[0-9]{6}$').hasMatch(code);
  }
}

class MockPaymentGatewayService implements PaymentGatewayService {
  int _counter = 4817;

  @override
  Future<PaymentGatewayResult> processPayment({
    required String residentId,
    required int amount,
    required String methodLabel,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final ref = 'RKQ-20261210-${_counter.toString().padLeft(6, '0')}';
    _counter++;
    return PaymentGatewayResult(
      success: true,
      referenceNumber: ref,
      message: 'Simulasi pembayaran via $methodLabel berhasil dicatat.',
      isSimulated: true,
    );
  }
}

class MockWhatsAppService implements WhatsAppService {
  @override
  Future<WhatsAppDispatchResult> sendBulkDuesReminder({
    required List<String> phoneNumbers,
    required String monthLabel,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return WhatsAppDispatchResult(
      success: true,
      recipientCount: phoneNumbers.length,
      message:
          'Simulasi pengingat pembayaran $monthLabel dikirim ke ${phoneNumbers.length} warga lewat WhatsApp.',
      isSimulated: true,
    );
  }

  @override
  Future<WhatsAppDispatchResult> sendSupportMessage({
    required String senderName,
    required String senderPhone,
    required String category,
    required String content,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return const WhatsAppDispatchResult(
      success: true,
      recipientCount: 1,
      message: 'Simulasi pesan berhasil diteruskan ke Pengurus RT 05.',
      isSimulated: true,
    );
  }
}