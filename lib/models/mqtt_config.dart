/// Model representing MQTT configuration
class MqttConfig {
  final String broker;
  final int port;
  final String username;
  final String key;
  final String feed;

  const MqttConfig({
    required this.broker,
    required this.port,
    required this.username,
    required this.key,
    required this.feed,
  });

  factory MqttConfig.fromEnv(String username, String key) {
    return MqttConfig(
      broker: 'io.adafruit.com',
      port: 1883,
      username: username,
      key: key,
      feed: '$username/feeds/light_status',
    );
  }
}

