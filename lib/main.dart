import 'package:flutter/widgets.dart';
import 'package:se_project_frontend/src/app.dart';
import 'package:se_project_frontend/src/core/config/app_config.dart';
import 'package:se_project_frontend/src/core/di/app_dependencies.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final dependencies = AppDependencies.fromConfig(config);

  runApp(App(dependencies: dependencies));
}
