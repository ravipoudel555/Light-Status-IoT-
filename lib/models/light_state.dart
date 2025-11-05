/// Model representing the light state
class LightState {
  final bool isOn;
  final bool isConnected;

  const LightState({
    required this.isOn,
    required this.isConnected,
  });

  LightState copyWith({
    bool? isOn,
    bool? isConnected,
  }) {
    return LightState(
      isOn: isOn ?? this.isOn,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

