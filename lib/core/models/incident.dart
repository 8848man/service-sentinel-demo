import 'resolve_deck.dart';

export 'resolve_deck.dart';

enum IncidentSeverity { critical, major, minor }

enum IncidentStatus { open, inProgress, resolved }

enum LogLevel { error, warn, info }

class LogEntry {
  final String timestamp;
  final LogLevel level;
  final String message;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
  });
}

class Incident {
  final String id;
  final String title;
  final String summary;
  final IncidentSeverity severity;
  final IncidentStatus status;
  final String timestamp;
  final List<LogEntry> logs;

  /// Incident-owned deck instances. Each deck's ID is scoped to this incident
  /// (format: "${incidentId}__${templateId}"), so progress is always independent.
  final List<ResolveDeck> decks;

  /// The deck instance ID that was active when "Mark as Resolved" was pressed.
  final String? resolvedByDeckId;

  const Incident({
    required this.id,
    required this.title,
    required this.summary,
    required this.severity,
    required this.status,
    required this.timestamp,
    required this.logs,
    required this.decks,
    this.resolvedByDeckId,
  });

  Incident copyWith({
    IncidentSeverity? severity,
    IncidentStatus? status,
    String? resolvedByDeckId,
  }) {
    return Incident(
      id: id,
      title: title,
      summary: summary,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      timestamp: timestamp,
      logs: logs,
      decks: decks,
      resolvedByDeckId: resolvedByDeckId ?? this.resolvedByDeckId,
    );
  }
}
