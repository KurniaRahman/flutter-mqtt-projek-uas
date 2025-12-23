import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/sensor_data.dart';
import '../utils/constants.dart';

class MqttProvider extends ChangeNotifier {
  MqttServerClient? _client;
  
  // State Variables
  String connectionStatus = "Disconnected";
  String temp = "0";
  String hum = "0";
  String lumen = "0";
  String deviceStatus = "UNKNOWN";
  bool isReadOnly = false;

  // History Data
  List<SensorData> tempHistory = [];
  List<SensorData> humHistory = [];
  List<SensorData> lumenHistory = [];

  // Settings
  String broker = "103.103.23.207";
  String username = "uas25_arif";
  String password = "uas25_arif";

  bool get isConnected => connectionStatus == "Connected";

  Future<void> connect(String newBroker, String newUser, String newPass) async {
    broker = newBroker;
    username = newUser;
    password = newPass;
    
    // Logic Admin vs User
    isReadOnly = username.toLowerCase().contains("admin");

    _client = MqttServerClient(broker, 'FlutterClient-${DateTime.now().millisecondsSinceEpoch}');
    _client!.port = 1883;
    _client!.logging(on: false);
    _client!.keepAlivePeriod = 20;

    final connMess = MqttConnectMessage()
        .withClientIdentifier('FlutterApp')
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);
    _client!.connectionMessage = connMess;

    try {
      connectionStatus = "Connecting...";
      notifyListeners();
      await _client!.connect(username, password);
    } catch (e) {
      connectionStatus = "Failed: $e";
      notifyListeners();
      return;
    }

    if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
      connectionStatus = "Connected";
      _subscribeTopics();
      _listenToUpdates();
    } else {
      connectionStatus = "Disconnected";
    }
    notifyListeners();
  }

  void _subscribeTopics() {
    _client!.subscribe(MqttTopics.suhu, MqttQos.atMostOnce);
    _client!.subscribe(MqttTopics.hum, MqttQos.atMostOnce);
    _client!.subscribe(MqttTopics.lumen, MqttQos.atMostOnce);
    _client!.subscribe(MqttTopics.status, MqttQos.atMostOnce);
  }

  void _listenToUpdates() {
    _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      final MqttPublishMessage recMess = c![0].payload as MqttPublishMessage;
      final String payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
      final String topic = c[0].topic;

      if (topic == MqttTopics.suhu) {
        temp = payload;
        _addToHistory(tempHistory, payload);
      } else if (topic == MqttTopics.hum) {
        hum = payload;
        _addToHistory(humHistory, payload);
      } else if (topic == MqttTopics.lumen) {
        lumen = payload;
        _addToHistory(lumenHistory, payload);
      } else if (topic == MqttTopics.status) {
        deviceStatus = payload;
      }
      notifyListeners();
    });
  }

  void _addToHistory(List<SensorData> list, String val) {
    list.add(SensorData(DateTime.now(), double.tryParse(val) ?? 0));
    if (list.length > 20) list.removeAt(0); // Batasi memori
  }

  void sendCommand(String cmd) {
    if (isConnected && !isReadOnly) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(cmd);
      _client!.publishMessage(MqttTopics.status, MqttQos.atLeastOnce, builder.payload!);
    }
  }

  void disconnect() {
    _client?.disconnect();
    connectionStatus = "Disconnected";
    notifyListeners();
  }
}