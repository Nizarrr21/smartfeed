import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/feeding_schedule.dart';
import '../providers/schedule_provider.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Pemberian Makan'),
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, scheduleProvider, _) {
          if (scheduleProvider.schedules.isEmpty) {
            return const Center(
              child: Text('Belum ada jadwal'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scheduleProvider.schedules.length,
            itemBuilder: (context, index) {
              final schedule = scheduleProvider.schedules[index];
              return _buildScheduleCard(context, schedule, scheduleProvider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditScheduleDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildScheduleCard(
    BuildContext context,
    FeedingSchedule schedule,
    ScheduleProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: schedule.isEnabled ? Colors.blue : Colors.grey,
          child: const Icon(Icons.schedule, color: Colors.white),
        ),
        title: Text(
          schedule.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Waktu: ${schedule.timeString}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              schedule.daysString,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: schedule.isEnabled,
              onChanged: (value) {
                provider.toggleSchedule(schedule.id);
              },
            ),
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showAddEditScheduleDialog(context, schedule);
                } else if (value == 'delete') {
                  _showDeleteConfirmation(context, schedule, provider);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditScheduleDialog(BuildContext context, FeedingSchedule? schedule) {
    final isEdit = schedule != null;
    final nameController = TextEditingController(text: schedule?.name ?? '');
    TimeOfDay selectedTime = schedule != null
        ? TimeOfDay(hour: schedule.hour, minute: schedule.minute)
        : const TimeOfDay(hour: 7, minute: 0);
    List<int> selectedDays = schedule?.activeDays ?? [1, 2, 3, 4, 5, 6, 7];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(isEdit ? 'Edit Jadwal' : 'Tambah Jadwal'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Jadwal',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Waktu'),
                    subtitle: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (time != null) {
                        setState(() {
                          selectedTime = time;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Hari Aktif:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildDayChip('Sen', 1, selectedDays, setState),
                      _buildDayChip('Sel', 2, selectedDays, setState),
                      _buildDayChip('Rab', 3, selectedDays, setState),
                      _buildDayChip('Kam', 4, selectedDays, setState),
                      _buildDayChip('Jum', 5, selectedDays, setState),
                      _buildDayChip('Sab', 6, selectedDays, setState),
                      _buildDayChip('Min', 7, selectedDays, setState),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nama jadwal harus diisi')),
                    );
                    return;
                  }

                  final newSchedule = FeedingSchedule(
                    id: schedule?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,
                    hour: selectedTime.hour,
                    minute: selectedTime.minute,
                    isEnabled: schedule?.isEnabled ?? true,
                    activeDays: selectedDays,
                  );

                  final provider = Provider.of<ScheduleProvider>(context, listen: false);
                  if (isEdit) {
                    provider.updateSchedule(newSchedule);
                  } else {
                    provider.addSchedule(newSchedule);
                  }

                  Navigator.pop(context);
                },
                child: Text(isEdit ? 'Simpan' : 'Tambah'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayChip(String label, int day, List<int> selectedDays, StateSetter setState) {
    final isSelected = selectedDays.contains(day);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            selectedDays.add(day);
          } else {
            selectedDays.remove(day);
          }
        });
      },
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    FeedingSchedule schedule,
    ScheduleProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: Text('Apakah Anda yakin ingin menghapus jadwal "${schedule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteSchedule(schedule.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
