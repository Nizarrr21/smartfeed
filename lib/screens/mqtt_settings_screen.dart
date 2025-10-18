import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/sensor_provider.dart';

class MqttSettingsScreen extends StatefulWidget {
  const MqttSettingsScreen({Key? key}) : super(key: key);

  @override
  State<MqttSettingsScreen> createState() => _MqttSettingsScreenState();
}

class _MqttSettingsScreenState extends State<MqttSettingsScreen> {
  final _brokerController = TextEditingController();
  final _portController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _brokerController.text = prefs.getString('mqtt_broker') ?? 'broker.hivemq.com';
      _portController.text = prefs.getInt('mqtt_port')?.toString() ?? '1883';
    });
  }

  Future<void> _saveAndConnect() async {
    final broker = _brokerController.text.trim();
    final port = int.tryParse(_portController.text.trim());

    if (broker.isEmpty) {
      _showError('Broker tidak boleh kosong');
      return;
    }

    if (port == null || port <= 0 || port > 65535) {
      _showError('Port harus antara 1-65535');
      return;
    }

    setState(() => _isLoading = true);

    // Save to preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mqtt_broker', broker);
    await prefs.setInt('mqtt_port', port);

    // Connect with new settings
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    final success = await sensorProvider.connect(broker: broker, port: port);

    setState(() => _isLoading = false);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil terhubung ke broker MQTT'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      _showError('Gagal terhubung. Periksa broker dan port');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _brokerController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan MQTT'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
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
                          'Broker MQTT Publik',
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
                      'Broker yang bisa digunakan:\n'
                      '• broker.hivemq.com (port 1883)\n'
                      '• test.mosquitto.org (port 1883)\n'
                      '• broker.emqx.io (port 1883)\n'
                      '• mqtt.eclipseprojects.io (port 1883)',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _brokerController,
              decoration: const InputDecoration(
                labelText: 'Broker Address',
                hintText: 'broker.hivemq.com',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.dns),
                helperText: 'Alamat server MQTT broker',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _portController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Port',
                hintText: '1883',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.settings_input_antenna),
                helperText: 'Port MQTT (default: 1883)',
              ),
            ),
            const SizedBox(height: 24),
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                return Card(
                  color: provider.isConnected 
                      ? Colors.green.shade50 
                      : Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          provider.isConnected 
                              ? Icons.check_circle 
                              : Icons.error,
                          color: provider.isConnected 
                              ? Colors.green 
                              : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status Koneksi',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: provider.isConnected 
                                      ? Colors.green.shade700 
                                      : Colors.red.shade700,
                                ),
                              ),
                              Text(
                                provider.isConnected 
                                    ? 'Terhubung ke MQTT broker' 
                                    : 'Tidak terhubung',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _saveAndConnect,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.wifi),
              label: Text(_isLoading ? 'Menghubungkan...' : 'Simpan & Hubungkan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                // Reset to default
                setState(() {
                  _brokerController.text = 'broker.hivemq.com';
                  _portController.text = '1883';
                });
              },
              icon: const Icon(Icons.restore),
              label: const Text('Reset ke Default'),
            ),
          ],
        ),
      ),
    );
  }
}
