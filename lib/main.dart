import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/mqtt_service.dart';
import 'services/notification_service.dart';
import 'providers/sensor_provider.dart';
import 'providers/schedule_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification service
  await NotificationService().initialize();
  
  // Load MQTT settings
  final prefs = await SharedPreferences.getInstance();
  final broker = prefs.getString('mqtt_broker') ?? 'broker.hivemq.com';
  final port = prefs.getInt('mqtt_port') ?? 1883;
  
  runApp(MyApp(broker: broker, port: port));
}

class MyApp extends StatelessWidget {
  final String broker;
  final int port;
  
  const MyApp({super.key, required this.broker, required this.port});

  @override
  Widget build(BuildContext context) {
    final mqttService = MqttService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SensorProvider(mqttService)..connect(broker: broker, port: port),
        ),
        ChangeNotifierProvider(
          create: (context) => ScheduleProvider(mqttService),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Fish Feeder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
