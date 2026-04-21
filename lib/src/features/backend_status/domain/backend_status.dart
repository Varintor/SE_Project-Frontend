class BackendStatus {
  BackendStatus({
    required this.label,
    required this.message,
    required this.isHealthy,
  });

  final String label;
  final String message;
  final bool isHealthy;

  factory BackendStatus.fromJson(Map<String, dynamic> json) {
    final statusText = json['status']?.toString().toLowerCase();
    final isHealthy =
        json['healthy'] == true ||
        json['success'] == true ||
        statusText == 'ok' ||
        statusText == 'healthy' ||
        statusText == 'up';

    final label = isHealthy
        ? 'Backend reachable'
        : 'Backend responded with warnings';
    final message =
        json['message']?.toString() ??
        json['detail']?.toString() ??
        (isHealthy
            ? 'The backend answered successfully.'
            : 'The backend responded, but the payload reported an issue.');

    return BackendStatus(label: label, message: message, isHealthy: isHealthy);
  }
}
