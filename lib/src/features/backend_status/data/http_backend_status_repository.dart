import 'package:se_project_frontend/src/core/network/api_client.dart';
import 'package:se_project_frontend/src/features/backend_status/data/backend_status_repository.dart';
import 'package:se_project_frontend/src/features/backend_status/domain/backend_status.dart';

class HttpBackendStatusRepository implements BackendStatusRepository {
  HttpBackendStatusRepository({
    required ApiClient apiClient,
    required String healthCheckPath,
  }) : _apiClient = apiClient,
       _healthCheckPath = healthCheckPath;

  final ApiClient _apiClient;
  final String _healthCheckPath;

  @override
  Future<BackendStatus> fetchStatus() async {
    final json = await _apiClient.getJson(_healthCheckPath);
    return BackendStatus.fromJson(json);
  }
}
