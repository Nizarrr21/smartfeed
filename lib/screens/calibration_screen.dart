import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({Key? key}) : super(key: key);

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  final _tdsController = TextEditingController();
  final _tempController = TextEditingController();

  @override
  void dispose() {
    _tdsController.dispose();
    _tempController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalibrasi Sensor'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildTdsCalibration(),
            const SizedBox(height: 16),
            _buildTemperatureCalibration(),
            const SizedBox(height: 16),
            _buildCalibrationStatus(),
            const SizedBox(height: 16),
            _buildConnectionSettings(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  'Petunjuk Kalibrasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '• TDS: Celupkan sensor ke larutan kalibrasi standar (mis: 1413 ppm)\n'
              '• Suhu: Gunakan termometer referensi yang akurat\n'
              '• Tunggu pembacaan stabil sebelum kalibrasi\n'
              '• Kalibrasi akan disimpan di ESP32',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTdsCalibration() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.opacity, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Kalibrasi TDS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text('Pembacaan Saat Ini:'),
                      Text(
                        '${provider.tdsValue.toStringAsFixed(1)} ppm',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _tdsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nilai TDS Standar (ppm)',
                hintText: 'Contoh: 1413',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.science),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _calibrateTds(context),
              icon: const Icon(Icons.tune),
              label: const Text('Kalibrasi TDS'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemperatureCalibration() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.thermostat, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Kalibrasi Suhu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text('Pembacaan Saat Ini:'),
                      Text(
                        '${provider.temperature.toStringAsFixed(1)} °C',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _tempController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Suhu Aktual (°C)',
                hintText: 'Contoh: 25.5',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.device_thermostat),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _calibrateTemperature(context),
              icon: const Icon(Icons.tune),
              label: const Text('Kalibrasi Suhu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalibrationStatus() {
    return Consumer<SensorProvider>(
      builder: (context, provider, _) {
        if (provider.calibrationStatus.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    const Text(
                      'Status Kalibrasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  provider.calibrationStatus,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionSettings() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.settings, color: Colors.grey),
                const SizedBox(width: 8),
                const Text(
                  'Pengaturan Koneksi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      leading: Icon(
                        provider.isConnected ? Icons.wifi : Icons.wifi_off,
                        color: provider.isConnected ? Colors.green : Colors.red,
                      ),
                      title: const Text('Status Koneksi'),
                      subtitle: Text(
                        provider.isConnected ? 'Terhubung ke MQTT' : 'Tidak Terhubung',
                      ),
                    ),
                    if (!provider.isConnected)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton.icon(
                          onPressed: () => _reconnect(context),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Hubungkan Ulang'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _calibrateTds(BuildContext context) {
    final value = double.tryParse(_tdsController.text);
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nilai TDS yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<SensorProvider>(context, listen: false);
    if (!provider.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak terhubung ke MQTT'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    provider.calibrateTds(value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kalibrasi TDS $value ppm dikirim ke ESP32'),
        backgroundColor: Colors.green,
      ),
    );
    _tdsController.clear();
  }

  void _calibrateTemperature(BuildContext context) {
    final value = double.tryParse(_tempController.text);
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nilai suhu yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<SensorProvider>(context, listen: false);
    if (!provider.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak terhubung ke MQTT'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    provider.calibrateTemperature(value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kalibrasi suhu $value °C dikirim ke ESP32'),
        backgroundColor: Colors.green,
      ),
    );
    _tempController.clear();
  }

  void _reconnect(BuildContext context) {
    final provider = Provider.of<SensorProvider>(context, listen: false);
    provider.connect();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Menghubungkan ke MQTT...')),
    );
  }
}
