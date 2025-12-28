import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  static const _kProjectsKey = 'projects';
  static const _kTasksKey = 'tasks';
  static const _kEntriesKey = 'timeEntries';

  final List<Project> _projects = [];
  final List<Task> _tasks = [];
  final List<TimeEntry> _entries = [];

  final _uuid = const Uuid();

  bool _initialized = false;

  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<TimeEntry> get entries => List.unmodifiable(_entries);

  TimeEntryProvider() {
    _init();
  }

  Future<void> _init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();

    final projectsJson = prefs.getString(_kProjectsKey);
    if (projectsJson != null) {
      final list = jsonDecode(projectsJson) as List<dynamic>;
      _projects.addAll(list.map((e) => Project.fromJson(e)));
    } else {
      // Add some sample projects
      _projects.addAll([
        Project(id: '1', name: 'Project Alpha'),
        Project(id: '2', name: 'Project Beta'),
        Project(id: '3', name: 'Project Gamma'),
      ]);
    }

    final tasksJson = prefs.getString(_kTasksKey);
    if (tasksJson != null) {
      final list = jsonDecode(tasksJson) as List<dynamic>;
      _tasks.addAll(list.map((e) => Task.fromJson(e)));
    } else {
      _tasks.addAll([
        Task(id: '1', name: 'Task A'),
        Task(id: '2', name: 'Task B'),
        Task(id: '3', name: 'Task C'),
      ]);
    }

    final entriesJson = prefs.getString(_kEntriesKey);
    if (entriesJson != null) {
      final list = jsonDecode(entriesJson) as List<dynamic>;
      _entries.addAll(list.map((e) => TimeEntry.fromJson(e)));
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProjectsKey, jsonEncode(_projects.map((p) => p.toJson()).toList()));
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTasksKey, jsonEncode(_tasks.map((t) => t.toJson()).toList()));
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kEntriesKey, jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }

  void addProject(String name) {
    final id = DateTime.now().toIso8601String();
    _projects.add(Project(id: id, name: name));
    _saveProjects();
    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    // also remove entries for that project
    _entries.removeWhere((e) => e.projectId == id);
    _saveProjects();
    _saveEntries();
    notifyListeners();
  }

  void addTask(String name) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _tasks.add(Task(id: id, name: name));
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _entries.removeWhere((e) => e.taskId == id);
    _saveTasks();
    _saveEntries();
    notifyListeners();
  }

  void addTimeEntry({required String projectId, required String taskId, required double hours, required DateTime date, String notes = ''}) {
    final id = _uuid.v4();
    final entry = TimeEntry(id: id, projectId: projectId, taskId: taskId, hours: hours, date: date, notes: notes);
    _entries.add(entry);
    _saveEntries();
    notifyListeners();
  }

  void deleteTimeEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    _saveEntries();
    notifyListeners();
  }

  Map<String, List<TimeEntry>> groupedByProject() {
    final Map<String, List<TimeEntry>> map = {};
    for (final e in _entries) {
      map.putIfAbsent(e.projectId, () => []).add(e);
    }
    return map;
  }
}
