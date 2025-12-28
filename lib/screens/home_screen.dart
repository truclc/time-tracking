import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/time_entry_provider.dart';
import '../models/time_entry.dart';
import '../models/project.dart';
import '../models/task.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.hourglass_empty, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('No time entries yet!', style: TextStyle(fontSize: 18)),
          SizedBox(height: 8),
          Text('Tap the + button to add your first entry.'),
        ],
      ),
    );
  }

  Widget _entryCard(BuildContext context, TimeEntry e, TimeEntryProvider provider) {
    final project = provider.projects.firstWhere((p) => p.id == e.projectId, orElse: () => Project(id: '0', name: 'Unknown'));
    final task = provider.tasks.firstWhere((t) => t.id == e.taskId, orElse: () => Task(id: '0', name: 'Unknown'));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${project.name} - ${task.name}', style: const TextStyle(color: Colors.teal, fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Total Time: ${e.hours.toStringAsFixed(e.hours.truncateToDouble() == e.hours ? 0 : 2)} hours'),
                  const SizedBox(height: 4),
                  Text('Date: ${DateFormat.yMMMd().format(e.date)}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  if (e.notes.isNotEmpty) Text('Note: ${e.notes}'),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () async {
                final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete entry?'),
                        content: const Text('Are you sure you want to delete this time entry?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                        ],
                      ),
                    ) ??
                    false;
                if (ok) provider.deleteTimeEntry(e.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllEntries(BuildContext context, TimeEntryProvider provider) {
    if (provider.entries.isEmpty) return _buildEmpty();
    return ListView.builder(
      itemCount: provider.entries.length,
      itemBuilder: (context, i) {
        final e = provider.entries[provider.entries.length - 1 - i]; // newest first
        return _entryCard(context, e, provider);
      },
    );
  }

  Widget _buildGrouped(BuildContext context, TimeEntryProvider provider) {
    final grouped = provider.groupedByProject();
    if (grouped.isEmpty) return _buildEmpty();

    final projectIds = grouped.keys.toList();
    return ListView.builder(
      itemCount: projectIds.length,
      itemBuilder: (context, i) {
        final pid = projectIds[i];
        final entries = grouped[pid]!;
        final project = provider.projects.firstWhere((p) => p.id == pid, orElse: () => Project(id: pid, name: 'Unknown'));
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.name, style: const TextStyle(color: Colors.teal, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...entries.map((e) {
                  final task = provider.tasks.firstWhere((t) => t.id == e.taskId, orElse: () => Task(id: '0', name: 'Unknown'));
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Text('- ${task.name}: ${e.hours.toStringAsFixed(e.hours.truncateToDouble() == e.hours ? 0 : 2)} hours (${DateFormat.yMMMd().format(e.date)})'),
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Time Tracking'),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(child: Center(child: Text('Menu'))),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('Projects'),
                onTap: () => Navigator.pushNamed(context, '/manage'),
              ),
              ListTile(
                leading: const Icon(Icons.checklist),
                title: const Text('Tasks'),
                onTap: () => Navigator.pushNamed(context, '/manage'),
              ),
            ],
          ),
        ),
        body: TabBarView(children: [
          _buildAllEntries(context, provider),
          _buildGrouped(context, provider),
        ]),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.amber,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: () => Navigator.pushNamed(context, '/add'),
        ),
      ),
    );
  }
}
