/// Stable boundary for future telemetry, inventory, or edge integrations.
///
/// Phase 1 intentionally provides no implementations. Future integrations can
/// publish normalized events without coupling device protocols to UI code.
abstract interface class OperationsIntegration {
  Future<void> connect();
  Future<void> disconnect();
  Stream<OperationsEvent> get events;
}

class OperationsEvent {
  const OperationsEvent({
    required this.source,
    required this.type,
    required this.occurredAt,
    required this.payload,
  });

  final String source;
  final String type;
  final DateTime occurredAt;
  final Map<String, Object?> payload;
}
