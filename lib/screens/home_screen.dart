import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/schedule_provider.dart';
import 'schedule_screen.dart';
import 'calibration_screen.dart';
import 'mqtt_settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Fish Feeder'),
        actions: [
          Consumer<SensorProvider>(
            builder: (context, sensorProvider, _) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Row(
                    children: [
                      Icon(
                        sensorProvider.isConnected 
                            ? Icons.wifi 
                            : Icons.wifi_off,
                        color: sensorProvider.isConnected 
                            ? Colors.green 
                            : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        sensorProvider.isConnected ? 'Online' : 'Offline',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mqtt',
                child: Row(
                  children: [
                    Icon(Icons.wifi_tethering, size: 20),
                    SizedBox(width: 8),
                    Text('Pengaturan MQTT'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'calibrate',
                child: Row(
                  children: [
                    Icon(Icons.tune, size: 20),
                    SizedBox(width: 8),
                    Text('Kalibrasi Sensor'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'mqtt') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MqttSettingsScreen(),
                  ),
                );
              } else if (value == 'calibrate') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CalibrationScreen(),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSensorCard(context),
              const SizedBox(height: 16),
              _buildFeedButton(context),
              const SizedBox(height: 16),
              _buildSchedulePreview(context),
              const SizedBox(height: 16),
              _buildStatusCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSensorCard(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, sensorProvider, _) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text(
                  'Data Sensor',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildSensorItem(
                        icon: Icons.opacity,
                        label: 'TDS',
                        value: '${sensorProvider.tdsValue.toStringAsFixed(0)} ppm',
                        status: sensorProvider.getTdsStatusText(),
                        color: sensorProvider.getTdsStatusColor(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSensorItem(
                        icon: Icons.thermostat,
                        label: 'Suhu',
                        value: '${sensorProvider.temperature.toStringAsFixed(1)} °C',
                        status: sensorProvider.getTemperatureStatusText(),
                        color: sensorProvider.getTemperatureStatusColor(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSensorItem({
    required IconData icon,
    required String label,
    required String value,
    required String status,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedButton(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, sensorProvider, _) {
        return ElevatedButton(
          onPressed: sensorProvider.isConnected
              ? () {
                  sensorProvider.sendFeedCommand();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Perintah pemberian makan terkirim'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.restaurant, size: 28),
              SizedBox(width: 12),
              Text(
                'BERI MAKAN SEKARANG',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSchedulePreview(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Pemberian Makan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ScheduleScreen(),
                      ),
                    );
                  },
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Consumer<ScheduleProvider>(
              builder: (context, scheduleProvider, _) {
                final activeSchedules = scheduleProvider.schedules
                    .where((s) => s.isEnabled)
                    .take(3)
                    .toList();

                if (activeSchedules.isEmpty) {
                  return const Text('Tidak ada jadwal aktif');
                }

                return Column(
                  children: activeSchedules.map((schedule) {
                    return ListTile(
                      leading: Icon(
                        Icons.schedule,
                        color: Colors.blue,
                      ),
                      title: Text(schedule.name),
                      subtitle: Text(schedule.daysString),
                      trailing: Text(
                        schedule.timeString,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, sensorProvider, _) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Sistem',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  sensorProvider.status,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
