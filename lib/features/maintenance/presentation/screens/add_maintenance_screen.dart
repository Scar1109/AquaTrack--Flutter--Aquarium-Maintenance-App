import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../domain/maintenance_log_model.dart';
import '../../data/maintenance_repository.dart';

class AddMaintenanceScreen extends ConsumerStatefulWidget {
  const AddMaintenanceScreen({super.key});

  @override
  ConsumerState<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends ConsumerState<AddMaintenanceScreen> {
  TaskType _selectedType = TaskType.water_change;
  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 1));
  RecurrenceFrequency _recurrence = RecurrenceFrequency.none;
  final _notesController = TextEditingController();
  bool _isSaving = false;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (time != null) {
        setState(() {
          _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  Future<void> _saveTask() async {
    setState(() => _isSaving = true);
    try {
      final newTask = MaintenanceLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        pondId: 'all', // For now, global task
        userId: 'user1',
        scheduledDate: _selectedDate,
        taskType: _selectedType,
        notes: _notesController.text,
        recurrence: _recurrence,
      );

      await ref.read(maintenanceRepositoryProvider).addOrUpdateTask(newTask);
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Maintenance'),
        actions: [
          if (_isSaving)
            const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator.adaptive()))
          else
            TextButton(onPressed: _saveTask, child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Task Details', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ),
          IosRoundedCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Type'),
                  trailing: DropdownButton<TaskType>(
                    value: _selectedType,
                    underline: const SizedBox(),
                    items: TaskType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(type.icon, color: type.color, size: 20),
                            const SizedBox(width: 8),
                            Text(type.displayName),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedType = val);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('Date & Time'),
                  trailing: Text(
                    DateFormat('MMM d, yyyy  h:mm a').format(_selectedDate),
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  onTap: _pickDateTime,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.repeat),
                  title: const Text('Repeat'),
                  trailing: DropdownButton<RecurrenceFrequency>(
                    value: _recurrence,
                    underline: const SizedBox(),
                    items: RecurrenceFrequency.values.map((freq) {
                      return DropdownMenuItem(value: freq, child: Text(freq.name.toUpperCase()));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _recurrence = val);
                    },
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Notes', style: TextStyle(fontSize: 16, color: Colors.grey)),
          ),
          IosRoundedCard(
            child: TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Add description, instructions, or required materials...',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
