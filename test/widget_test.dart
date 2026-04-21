import 'package:flutter_test/flutter_test.dart';
import 'package:se_project_frontend/src/app.dart';
import 'package:se_project_frontend/src/core/config/app_config.dart';
import 'package:se_project_frontend/src/core/di/app_dependencies.dart';
import 'package:se_project_frontend/src/features/backend_status/data/backend_status_repository.dart';
import 'package:se_project_frontend/src/features/backend_status/domain/backend_status.dart';

void main() {
  testWidgets('shows configured backend information', (tester) async {
    final config = AppConfig(
      appName: 'SE Project Frontend',
      apiBaseUrl: 'https://example.com/api',
      healthCheckPath: '/health',
    );

    await tester.pumpWidget(
      App(
        dependencies: AppDependencies.forTesting(
          config: config,
          backendStatusRepository: _FakeBackendStatusRepository(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Frontend Ready for Backend'), findsOneWidget);
    expect(find.text('Base URL: https://example.com/api'), findsOneWidget);
    expect(find.text('Backend reachable'), findsOneWidget);
  });
}

class _FakeBackendStatusRepository implements BackendStatusRepository {
  @override
  Future<BackendStatus> fetchStatus() async {
    return BackendStatus(
      label: 'Backend reachable',
      message: 'The backend answered successfully.',
      isHealthy: true,
    );
  }
}
