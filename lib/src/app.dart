import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/core/di/app_dependencies.dart';
import 'package:se_project_frontend/src/features/petto/presentation/petto_app_page.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class App extends StatelessWidget {
  const App({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: dependencies.config.appName,
      debugShowCheckedModeBanner: false,
      theme: buildPettoTheme(),
      scrollBehavior: const _NoStretchScrollBehavior(),
      home: const PettoAppPage(),
    );
  }
}
