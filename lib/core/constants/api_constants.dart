import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  // Ganti dengan IP Wi-Fi laptop jika menguji lewat HP Android fisik (contoh: 'http://192.168.1.10:3000/api')
  static const String customBaseUrl = '';

  static String get baseUrl {
    if (customBaseUrl.isNotEmpty) return customBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://https://rukunq.vercel.app';
  }
}
