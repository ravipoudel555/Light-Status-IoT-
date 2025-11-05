import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'controllers/mqtt_controller.dart';
import 'models/mqtt_config.dart';
import 'views/iot_light_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Get credentials from environment
    final username = dotenv.get('ADAFRUIT_IO_USERNAME');
    final key = dotenv.get('ADAFRUIT_IO_KEY');
    final config = MqttConfig.fromEnv(username, key);

    return ChangeNotifierProvider(
      create: (_) {
        final controller = MqttController();
        controller.initialize(config);
        return controller;
      },
      child: MaterialApp(
        title: 'IoT Light Controller',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.deepPurple, useMaterial3: true),
        home: const IoTLightPage(),
      ),
    );
  }
}
