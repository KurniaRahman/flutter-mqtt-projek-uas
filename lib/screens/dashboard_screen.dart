import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';
import '../widgets/sensor_card.dart';
import '../utils/constants.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MqttProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===============================================
          // HEADER BARU: JUDUL KIRI - IKON STATUS KANAN
          // ===============================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pisahkan kiri dan kanan mentok
            crossAxisAlignment: CrossAxisAlignment.start, // Rata atas
            children: [
              // BAGIAN KIRI: JUDUL & USER (Flexible agar tidak nabrak)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "SYSTEM MONITOR",
                      style: TextStyle(
                        fontSize: 24, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.white,
                        letterSpacing: 1.0, // Memberi jarak antar huruf agar futuristik
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "USER: ${provider.username.toUpperCase()}",
                        style: const TextStyle(
                          color: AppColors.primary, 
                          fontSize: 12,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 15), // Jarak aman antara teks dan ikon
              
              // BAGIAN KANAN: SIMBOL STATUS SAJA
              _buildStatusIcon(provider.connectionStatus, provider.isConnected),
            ],
          ),
          
          const SizedBox(height: 25), // Beri jarak lebih ke konten bawah
          
          // ===============================================
          // GRID SENSOR
          // ===============================================
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.85,
              children: [
                SensorCard(title: "TEMP", value: provider.temp, unit: "°C", color: AppColors.accentTemp, icon: Icons.thermostat),
                SensorCard(title: "HUMIDITY", value: provider.hum, unit: "%", color: AppColors.accentHum, icon: Icons.water_drop),
                SensorCard(title: "LUMEN", value: provider.lumen, unit: "Lux", color: AppColors.accentLumen, icon: Icons.light_mode),
                _buildDeviceStatusCard(provider.deviceStatus),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // ===============================================
          // CONTROL PANEL
          // ===============================================
          if (!provider.isReadOnly)
            _buildControlPanel(provider)
          else
            _buildReadOnlyBanner(),
        ],
      ),
    );
  }

  // WIDGET BARU: HANYA IKON BULAT (SIMPEL)
  Widget _buildStatusIcon(String status, bool isConnected) {
    Color statusColor;
    IconData statusIcon;

    // Logika Warna & Ikon
    if (isConnected) {
      statusColor = Colors.greenAccent;
      statusIcon = Icons.wifi;
    } else if (status.contains("Connecting")) {
      statusColor = Colors.orangeAccent;
      statusIcon = Icons.wifi_protected_setup;
    } else {
      statusColor = Colors.redAccent;
      statusIcon = Icons.wifi_off;
    }

    return Column(
      children: [
        Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1), // Background transparan tipis
            shape: BoxShape.circle,
            border: Border.all(color: statusColor.withOpacity(0.5), width: 2),
            boxShadow: [
              // Efek Glowing (Bersinar)
              BoxShadow(
                color: statusColor.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
              )
            ],
          ),
          child: Icon(statusIcon, color: statusColor, size: 24),
        ),
        const SizedBox(height: 4),
        // Teks status sangat kecil di bawah ikon (Opsional, agar tetap informatif tapi hemat tempat)
        Text(
          isConnected ? "ONLINE" : "OFFLINE",
          style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.bold),
        )
      ],
    );
  }

  Widget _buildDeviceStatusCard(String status) {
    // Menentukan warna teks berdasarkan isi status
    Color textColor = Colors.white;
    if(status == "MENGIRIM DATA" || status == "PERANGKAT AKTIF") {
      textColor = Colors.greenAccent;
    } else if (status.contains("IDLE") || status.contains("STOP")) {
      textColor = Colors.orangeAccent;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.router, color: textColor, size: 32),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              status.toUpperCase(), 
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 10),
          const Text("DEVICE STATUS", style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildControlPanel(MqttProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade900.withOpacity(0.4), Colors.purple.shade900.withOpacity(0.4)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
               onPressed: () => provider.sendCommand("START"),
               style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.green.withOpacity(0.2),
                 foregroundColor: Colors.greenAccent,
                 padding: const EdgeInsets.symmetric(vertical: 15),
                 side: const BorderSide(color: Colors.green, width: 1),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                 elevation: 10,
                 shadowColor: Colors.green.withOpacity(0.4),
               ),
               child: const Text("START", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton(
               onPressed: () => provider.sendCommand("STOP"),
               style: ElevatedButton.styleFrom(
                 backgroundColor: Colors.red.withOpacity(0.2),
                 foregroundColor: Colors.redAccent,
                 padding: const EdgeInsets.symmetric(vertical: 15),
                 side: const BorderSide(color: Colors.red, width: 1),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                 elevation: 10,
                 shadowColor: Colors.red.withOpacity(0.4),
               ),
               child: const Text("STOP", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black45, 
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withOpacity(0.5))
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.lock_outline, color: Colors.grey, size: 18),
          SizedBox(width: 8),
          Text("MONITORING MODE ONLY", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}