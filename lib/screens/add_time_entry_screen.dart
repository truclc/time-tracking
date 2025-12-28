import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({Key? key}) : super(key: key);

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _hoursController = TextEditingController(text: '1');
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _hoursController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    final projects = provider.projects;
    final tasks = provider.tasks;

    _selectedProjectId ??= projects.isNotEmpty ? projects.first.id : null;
    _selectedTaskId ??= tasks.isNotEmpty ? tasks.first.id : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Time Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 8),
            const Text('Project', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedProjectId,
              items: projects.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
              onChanged: (v) => setState(() => _selectedProjectId = v),
            ),
            const SizedBox(height: 12),
            const Text('Task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            DropdownButton<String>(
              isExpanded: true,
              value: _selectedTaskId,
              items: tasks.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
              onChanged: (v) => setState(() => _selectedTaskId = v),
            ),
            const SizedBox(height: 12),
            Text('Date: ${_selectedDate.toLocal().toIso8601String().split('T').first}'),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
                if (d != null) setState(() => _selectedDate = d);
              },
              child: const Text('Select Date'),
            ),
            const SizedBox(height: 12),
            const Text('Total Time (in hours)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            TextField(controller: _hoursController, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            const Text('Note', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            TextField(controller: _noteController),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final hours = double.tryParse(_hoursController.text) ?? 0.0;
                if (_selectedProjectId == null || _selectedTaskId == null) return;
                provider.addTimeEntry(projectId: _selectedProjectId!, taskId: _selectedTaskId!, hours: hours, date: _selectedDate, notes: _noteController.text);
                Navigator.pop(context);
              },
              child: const Text('Save Time Entry'),
            )
          ],
        ),
      ),
    );
  }
}
