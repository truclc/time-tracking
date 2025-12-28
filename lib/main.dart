import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/time_entry_provider.dart';
import 'screens/home_screen.dart';
import 'screens/add_time_entry_screen.dart';
import 'screens/project_task_management_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TimeEntryProvider(),
      child: MaterialApp(
        title: 'Time Tracker',
        theme: ThemeData(primarySwatch: Colors.teal),
        initialRoute: '/',
        routes: {
          '/': (ctx) => const HomeScreen(),
          '/add': (ctx) => const AddTimeEntryScreen(),
          '/manage': (ctx) => const ProjectTaskManagementScreen(),
        },
      ),
    );
  }
}

