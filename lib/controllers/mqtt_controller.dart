import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/light_state.dart';
import '../models/mqtt_config.dart';

/// Controller for managing MQTT connection and light state
class MqttController extends ChangeNotifier {
  MqttServerClient? _client;
  LightState _state = const LightState(isOn: false, isConnected: false);
  MqttConfig? _config;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage?>>>? _subscription;

  LightState get state => _state;
  bool get isConnected => _state.isConnected;
  bool get isLightOn => _state.isOn;

  /// Initialize MQTT connection with configuration
  Future<void> initialize(MqttConfig config) async {
    _config = config;
    _client = MqttServerClient(config.broker, config.username);
    await connect();
  }

  /// Connect to MQTT broker
  Future<void> connect() async {
    if (_client == null || _config == null) return;

    try {
      _client!.port = _config!.port;
      _client!.keepAlivePeriod = 30;
      _client!.logging(on: false);
      _client!.onDisconnected = _onDisconnected;
      _client!.autoReconnect = true;
      _client!.secure = false;

      final connMessage = MqttConnectMessage()
          .authenticateAs(_config!.username, _config!.key)
          .withClientIdentifier(_config!.username)
          .startClean()
          .withWillQos(MqttQos.atMostOnce);

      _client!.connectionMessage = connMessage;

      await _client!.connect();

      _updateState(isConnected: true);
      _client!.subscribe(_config!.feed, MqttQos.atLeastOnce);

      // Listen for updates from Adafruit IO
      _subscription = _client!.updates!.listen((
        List<MqttReceivedMessage<MqttMessage?>>? c,
      ) {
        if (c != null && c.isNotEmpty) {
          final recMess = c[0].payload as MqttPublishMessage;
          final payload = MqttPublishPayload.bytesToStringAsString(
            recMess.payload.message,
          );
          debugPrint('Feed update: $payload');
          final isOn = payload.trim().toUpperCase() == 'ON';
          _updateState(isOn: isOn);
        }
      });
    } catch (e) {
      debugPrint('MQTT connection error: $e');
      _client?.disconnect();
      _updateState(isConnected: false);
    }
  }

  /// Toggle light state
  void toggleLight() {
    if (!_state.isConnected || _client == null || _config == null) return;

    final newState = !_state.isOn;
    final builder = MqttClientPayloadBuilder();
    builder.addString(newState ? 'ON' : 'OFF');
    _client!.publishMessage(
      _config!.feed,
      MqttQos.atLeastOnce,
      builder.payload!,
    );
    _updateState(isOn: newState);
  }

  /// Update state and notify listeners
  void _updateState({bool? isOn, bool? isConnected}) {
    _state = _state.copyWith(isOn: isOn, isConnected: isConnected);
    notifyListeners();
  }

  /// Handle disconnection
  void _onDisconnected() {
    debugPrint('Disconnected from MQTT');
    _updateState(isConnected: false);
  }

  /// Dispose resources
  @override
  void dispose() {
    _subscription?.cancel();
    _client?.disconnect();
    super.dispose();
  }
}
