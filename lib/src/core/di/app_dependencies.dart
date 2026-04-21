import 'package:se_project_frontend/src/core/config/app_config.dart';
import 'package:se_project_frontend/src/core/network/http_api_client.dart';
import 'package:se_project_frontend/src/features/backend_status/data/backend_status_repository.dart';
import 'package:se_project_frontend/src/features/backend_status/data/http_backend_status_repository.dart';
import 'package:se_project_frontend/src/features/backend_status/presentation/backend_status_controller.dart';

class AppDependencies {
  AppDependencies({
    required this.config,
    required this.backendStatusController,
  });

  final AppConfig config;
  final BackendStatusController backendStatusController;

  factory AppDependencies.fromConfig(AppConfig config) {
    final apiClient = HttpApiClient(baseUri: config.apiBaseUri);
    final repository = HttpBackendStatusRepository(
      apiClient: apiClient,
      healthCheckPath: config.healthCheckPath,
    );

    return AppDependencies(
      config: config,
      backendStatusController: BackendStatusController(repository: repository),
    );
  }

  factory AppDependencies.forTesting({
    required AppConfig config,
    required BackendStatusRepository backendStatusRepository,
  }) {
    return AppDependencies(
      config: config,
      backendStatusController: BackendStatusController(
        repository: backendStatusRepository,
      ),
    );
  }
}
