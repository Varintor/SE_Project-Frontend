import 'package:flutter/foundation.dart';
import 'package:se_project_frontend/src/features/backend_status/data/backend_status_repository.dart';
import 'package:se_project_frontend/src/features/backend_status/domain/backend_status.dart';

enum BackendStatusState { idle, loading, success, failure }

class BackendStatusController extends ChangeNotifier {
  BackendStatusController({required BackendStatusRepository repository})
    : _repository = repository;

  final BackendStatusRepository _repository;

  BackendStatusState _state = BackendStatusState.idle;
  BackendStatus? _status;
  String? _errorMessage;

  BackendStatusState get state => _state;
  BackendStatus? get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> loadStatus() async {
    _state = BackendStatusState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _status = await _repository.fetchStatus();
      _state = BackendStatusState.success;
    } catch (error) {
      _status = null;
      _state = BackendStatusState.failure;
      _errorMessage = error.toString();
    }

    notifyListeners();
  }
}
