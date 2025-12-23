import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _brokerCtrl;
  late TextEditingController _userCtrl;
  late TextEditingController _passCtrl;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<MqttProvider>(context, listen: false);
    _brokerCtrl = TextEditingController(text: provider.broker);
    _userCtrl = TextEditingController(text: provider.username);
    _passCtrl = TextEditingController(text: provider.password);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MqttProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("CONFIGURATION", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 30),
          _buildTextField("Broker IP", _brokerCtrl),
          const SizedBox(height: 15),
          _buildTextField("Username", _userCtrl),
          const SizedBox(height: 15),
          _buildTextField("Password", _passCtrl, isObscure: true),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                provider.connect(_brokerCtrl.text, _userCtrl.text, _passCtrl.text);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connecting...")));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(20),
              ),
              child: const Text("CONNECT TO MQTT", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => provider.disconnect(),
              child: const Text("Disconnect", style: TextStyle(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {bool isObscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
      ),
    );
  }
}