import 'package:se_project_frontend/src/features/backend_status/domain/backend_status.dart';

abstract class BackendStatusRepository {
  Future<BackendStatus> fetchStatus();
}
