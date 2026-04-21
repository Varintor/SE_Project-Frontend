import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/core/config/app_config.dart';
import 'package:se_project_frontend/src/features/backend_status/presentation/backend_status_controller.dart';

class BackendStatusPage extends StatefulWidget {
  const BackendStatusPage({
    super.key,
    required this.config,
    required this.controller,
  });

  final AppConfig config;
  final BackendStatusController controller;

  @override
  State<BackendStatusPage> createState() => _BackendStatusPageState();
}

class _BackendStatusPageState extends State<BackendStatusPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.loadStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Frontend Ready for Backend')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _SectionCard(
                title: 'Connection setup',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Base URL: ${widget.config.apiBaseUrl}'),
                    const SizedBox(height: 8),
                    Text('Health endpoint: ${widget.config.healthCheckPath}'),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.controller.loadStatus,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Check backend now'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Backend status',
                child: _StatusContent(controller: widget.controller),
              ),
              const SizedBox(height: 16),
              const _SectionCard(
                title: 'Suggested next step',
                child: Text(
                  'Add repositories per feature and keep every HTTP call inside '
                  'the data layer so screens stay easy to test and replace.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusContent extends StatelessWidget {
  const _StatusContent({required this.controller});

  final BackendStatusController controller;

  @override
  Widget build(BuildContext context) {
    switch (controller.state) {
      case BackendStatusState.idle:
      case BackendStatusState.loading:
        return const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Waiting for backend response...')),
          ],
        );
      case BackendStatusState.success:
        final status = controller.status!;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              status.isHealthy ? Icons.check_circle : Icons.warning_amber,
              color: status.isHealthy ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(status.message),
                ],
              ),
            ),
          ],
        );
      case BackendStatusState.failure:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connection failed',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              controller.errorMessage ??
                  'The frontend could not reach the backend yet.',
            ),
          ],
        );
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
