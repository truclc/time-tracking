import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';

class ProjectTaskManagementScreen extends StatelessWidget {
  const ProjectTaskManagementScreen({Key? key}) : super(key: key);

  Future<void> _showAddDialog(BuildContext context, String title, void Function(String) onAdd) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () { onAdd(controller.text); Navigator.pop(ctx); }, child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Manage'), bottom: const TabBar(tabs: [Tab(text: 'Projects'), Tab(text: 'Tasks')])),
        body: TabBarView(children: [
          // Projects
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(children: [
              Expanded(
                child: ListView.builder(
                  itemCount: provider.projects.length,
                  itemBuilder: (context, i) {
                    final p = provider.projects[i];
                    return ListTile(
                      title: Text(p.name),
                      trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => provider.deleteProject(p.id)),
                    );
                  },
                ),
              ),
              FloatingActionButton(
                onPressed: () => _showAddDialog(context, 'Add Project', (name) => provider.addProject(name)),
                child: const Icon(Icons.add),
              ),
            ]),
          ),
          // Tasks
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(children: [
              Expanded(
                child: ListView.builder(
                  itemCount: provider.tasks.length,
                  itemBuilder: (context, i) {
                    final t = provider.tasks[i];
                    return ListTile(
                      title: Text(t.name),
                      trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => provider.deleteTask(t.id)),
                    );
                  },
                ),
              ),
              FloatingActionButton(
                onPressed: () => _showAddDialog(context, 'Add Task', (name) => provider.addTask(name)),
                child: const Icon(Icons.add),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
