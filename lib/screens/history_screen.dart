import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';
import '../utils/constants.dart';
import '../models/sensor_data.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer agar otomatis update saat data masuk
    return Consumer<MqttProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "DATA ANALYTICS",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "Real-time Sensor History (Last 20 points)",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    // 1. Grafik Suhu
                    _buildFuturisticChart(
                      title: "Temperature",
                      unit: "°C",
                      currentValue: provider.temp,
                      data: provider.tempHistory,
                      color: AppColors.accentTemp,
                    ),
                    const SizedBox(height: 20),

                    // 2. Grafik Kelembapan
                    _buildFuturisticChart(
                      title: "Humidity",
                      unit: "%",
                      currentValue: provider.hum,
                      data: provider.humHistory,
                      color: AppColors.accentHum,
                    ),
                    const SizedBox(height: 20),

                    // 3. Grafik Lumen (SUDAH DITAMBAHKAN)
                    _buildFuturisticChart(
                      title: "Lumen (Light)",
                      unit: "Lux",
                      currentValue: provider.lumen,
                      data: provider.lumenHistory,
                      color: AppColors.accentLumen,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFuturisticChart({
    required String title,
    required String unit,
    required String currentValue,
    required List<SensorData> data,
    required Color color,
  }) {
    // Cek jika data kosong agar tidak error
    if (data.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: Center(
          child: Text(
            "Waiting for $title data...",
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      height: 280, // Tinggi kartu
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER KARTU: Judul Kiri, Nilai Besar Kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "LIVE GRAPH",
                    style: TextStyle(
                      color: Colors.grey.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currentValue,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      unit,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // AREA GRAFIK
          Expanded(
            child: LineChart(
              LineChartData(
                // 1. Interaksi Sentuh (Tooltip Nilai)
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) =>
                        Colors.black87, // Ganti tooltipBgColor
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        return LineTooltipItem(
                          '${barSpot.y} $unit',
                          TextStyle(color: color, fontWeight: FontWeight.bold),
                        );
                      }).toList();
                    },
                  ),
                  handleBuiltInTouches: true,
                ),

                // 2. Grid Latar Belakang (Tipis)
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _calculateInterval(
                    title,
                  ), // Interval dinamis
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.white10, strokeWidth: 1);
                  },
                ),

                // 3. Label Sumbu (Axis Titles)
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ), // Hide X axis (time) for clean look
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40, // Ruang untuk angka
                      interval: _calculateInterval(title),
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 4. Border Grafik
                borderData: FlBorderData(show: false),

                // 5. Data Garis (Line)
                lineBarsData: [
                  LineChartBarData(
                    spots: data
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.value))
                        .toList(),
                    isCurved: true, // Garis melengkung halus
                    color: color, // Warna garis utama
                    barWidth: 3,
                    isStrokeCapRound: true,

                    // Titik Data (Dot)
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 2,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: color,
                        );
                      },
                    ),

                    // Warna Gradient di Bawah Garis (Area Fill)
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.3), // Terang di atas
                          color.withOpacity(0.0), // Transparan di bawah
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],

                // Rentang Min/Max Sumbu Y agar grafik tidak gepeng
                minY: 0,
                maxY: _calculateMaxY(title),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi helper untuk menentukan batas atas grafik (biar rapi)
  double _calculateMaxY(String title) {
    if (title.contains("Temperature")) return 100; // Suhu max 100
    if (title.contains("Humidity")) return 100; // Hum max 100
    return 4096; // Lumen max 4095 (ESP32 Analog)
  }

  // Fungsi helper untuk interval garis grid
  double _calculateInterval(String title) {
    if (title.contains("Lumen")) return 1000; // Interval besar untuk Lumen
    return 20; // Interval 20 untuk suhu/hum
  }
}
