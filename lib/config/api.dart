import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get url {
    // Kalo Run di Chrome/Edge/Windows
    if (kIsWeb) {
      return "http://127.0.0.1:5000"; 
    } 
    // Kalo Run di Android Emulator
    else {
      return "http://10.0.2.2:5000";
    }
    // Note: Kalo run di HP Fisik, ganti return jadi IP Laptop (misal 192.168.1.XX:5000)
  }
}