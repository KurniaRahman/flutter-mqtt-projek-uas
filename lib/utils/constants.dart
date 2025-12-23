import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0A0E14);      // Deep Space Blue
  static const card = Color(0xFF1B232F);    // Card Background
  static const primary = Color(0xFF00F0FF); // Cyber Cyan
  static const accentTemp = Colors.orangeAccent;
  static const accentHum = Colors.cyanAccent;
  static const accentLumen = Colors.purpleAccent;
}

class MqttTopics {
  static const String suhu = "UAS25-IOT/43323005/SUHU";
  static const String hum = "UAS25-IOT/43323005/KELEMBAPAN";
  static const String lumen = "UAS25-IOT/43323005/LUMEN";
  static const String status = "UAS25-IOT/Status";
}