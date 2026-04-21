import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/core/di/app_dependencies.dart';
import 'package:se_project_frontend/src/features/backend_status/presentation/backend_status_page.dart';

class App extends StatelessWidget {
  const App({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: dependencies.config.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B7285)),
        scaffoldBackgroundColor: const Color(0xFFF4F7F8),
      ),
      home: BackendStatusPage(
        config: dependencies.config,
        controller: dependencies.backendStatusController,
      ),
    );
  }
}
