import 'dart:io' show Platform;

class ApiConfig {
  static String get urlBase {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }
}
