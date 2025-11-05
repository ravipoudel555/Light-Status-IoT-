import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/mqtt_controller.dart';

/// View for the IoT Light Controller page
class IoTLightPage extends StatelessWidget {
  const IoTLightPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('💡 IoT Light Controller'),
      ),
      body: Consumer<MqttController>(
        builder: (context, controller, child) {
          final state = controller.state;

          if (!state.isConnected) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lightbulb,
                  color: state.isOn ? Colors.yellow : Colors.grey,
                  size: 100,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: controller.toggleLight,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: state.isOn
                        ? Colors.orangeAccent
                        : Colors.grey[800],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                  ),
                  child: Text(
                    state.isOn ? 'Turn OFF' : 'Turn ON',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

