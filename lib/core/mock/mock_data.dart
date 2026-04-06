import '../models/incident.dart';
import '../models/checklist_step.dart';

// ── Deck templates ────────────────────────────────────────────────────────────
// These are canonical definitions. Never reference them directly from UI code.
// Always create per-incident instances via .forIncident(incidentId).

final restartFlowDeck = ResolveDeck(
  id: 'restart_flow',
  title: 'Restart Flow',
  steps: [
    ChecklistStep(
      id: 'restart_1',
      title: 'Cordon affected nodes',
      reason:
          'Prevents new traffic while allowing in-flight requests to drain safely',
    ),
    ChecklistStep(
      id: 'restart_2',
      title: 'Trigger rolling restart',
      reason:
          'Replaces pods sequentially to maintain minimum availability during recovery',
    ),
    ChecklistStep(
      id: 'restart_3',
      title: 'Verify health endpoints',
      reason:
          'Confirms service resumed accepting traffic before restoring full load',
    ),
  ],
);

final clearCacheDeck = ResolveDeck(
  id: 'clear_cache',
  title: 'Clear Cache',
  steps: [
    ChecklistStep(
      id: 'cache_1',
      title: 'Identify stale cache keys',
      reason: 'Targets only affected keys to minimize cache cold-start impact',
    ),
    ChecklistStep(
      id: 'cache_2',
      title: 'Issue cache invalidation',
      reason: 'Forces edge nodes to re-fetch from origin on next request',
    ),
    ChecklistStep(
      id: 'cache_3',
      title: 'Confirm propagation across regions',
      reason: 'Ensures consistency before removing the incident flag',
    ),
  ],
);

final scaleSystemDeck = ResolveDeck(
  id: 'scale_system',
  title: 'Scale System',
  steps: [
    ChecklistStep(
      id: 'scale_1',
      title: 'Check current resource utilization',
      reason: 'Establishes baseline before scaling to avoid over-provisioning',
    ),
    ChecklistStep(
      id: 'scale_2',
      title: 'Increase replica count by 2x',
      reason:
          'Provides headroom to absorb spike while root cause is investigated',
    ),
    ChecklistStep(
      id: 'scale_3',
      title: 'Monitor error rate post-scale',
      reason:
          'Validates that scaling resolved the bottleneck within SLO window',
    ),
  ],
);

/// All available deck templates, keyed by template ID.
/// Used only for the "Analyze More" escalation path lookup.
final allDecks = <String, ResolveDeck>{
  restartFlowDeck.id: restartFlowDeck,
  clearCacheDeck.id: clearCacheDeck,
  scaleSystemDeck.id: scaleSystemDeck,
};

// ── Incidents ─────────────────────────────────────────────────────────────────
// Each incident owns independent deck instances created via .forIncident().
// Deck IDs are scoped: "${incidentId}__${templateId}".

final mockIncidents = <Incident>[
  Incident(
    id: 'inc_001',
    title: 'DB Connection Pool Exhausted',
    summary:
        'Primary database is rejecting new connections. Pool saturation at 100%.',
    severity: IncidentSeverity.critical,
    status: IncidentStatus.open,
    timestamp: '14:18 UTC',
    decks: [
      restartFlowDeck.forIncident('inc_001'),
      scaleSystemDeck.forIncident('inc_001'),
    ],
    logs: [
      LogEntry(
        timestamp: '14:18:02',
        level: LogLevel.error,
        message: 'Connection pool limit reached: 500/500 active connections',
      ),
      LogEntry(
        timestamp: '14:18:09',
        level: LogLevel.error,
        message: 'New connection refused: pool exhausted on primary shard',
      ),
      LogEntry(
        timestamp: '14:18:21',
        level: LogLevel.warn,
        message: 'Retry storm detected: 2,400 retries/min from api-gateway',
      ),
      LogEntry(
        timestamp: '14:18:35',
        level: LogLevel.error,
        message: 'Query timeout after 30s: SELECT on users table unresponsive',
      ),
      LogEntry(
        timestamp: '14:18:47',
        level: LogLevel.warn,
        message: 'Circuit breaker opened on db-primary after 10 failures',
      ),
    ],
  ),
  Incident(
    id: 'inc_002',
    title: 'CDN Cache Stale on Edge Nodes',
    summary:
        'Edge nodes serving stale content. Cache invalidation not propagating.',
    severity: IncidentSeverity.major,
    status: IncidentStatus.inProgress,
    timestamp: '13:54 UTC',
    decks: [
      clearCacheDeck.forIncident('inc_002'),
      restartFlowDeck.forIncident('inc_002'),
    ],
    logs: [
      LogEntry(
        timestamp: '13:54:11',
        level: LogLevel.warn,
        message:
            'Stale cache headers detected: max-age mismatch on /api/v2/assets',
      ),
      LogEntry(
        timestamp: '13:55:03',
        level: LogLevel.warn,
        message:
            'Origin fallback spike: 340% increase in origin requests from edge',
      ),
      LogEntry(
        timestamp: '13:56:29',
        level: LogLevel.info,
        message:
            'Invalidation event queued but not acknowledged by 6/9 edge PoPs',
      ),
    ],
  ),
  Incident(
    id: 'inc_003',
    title: 'Auth Service Latency Spike',
    summary: 'Token validation p99 exceeding 2s. User login degraded.',
    severity: IncidentSeverity.critical,
    status: IncidentStatus.inProgress,
    timestamp: '14:27 UTC',
    decks: [
      scaleSystemDeck.forIncident('inc_003'),
      restartFlowDeck.forIncident('inc_003'),
    ],
    logs: [
      LogEntry(
        timestamp: '14:27:01',
        level: LogLevel.warn,
        message: 'JWT validation p99 latency: 2,341ms (SLO: 500ms)',
      ),
      LogEntry(
        timestamp: '14:27:14',
        level: LogLevel.error,
        message: '401 error rate increased to 8.2% on /auth/token endpoint',
      ),
      LogEntry(
        timestamp: '14:27:33',
        level: LogLevel.error,
        message: 'Auth replica auth-svc-3 unresponsive: health check failing',
      ),
      LogEntry(
        timestamp: '14:27:51',
        level: LogLevel.warn,
        message:
            'Session cache hit rate dropped to 34% — cold validation surge',
      ),
    ],
  ),
  Incident(
    id: 'inc_004',
    title: 'Scheduled Job Queue Backlog',
    summary:
        'Job queue depth peaked at 12k. Worker scaling resolved the backlog.',
    severity: IncidentSeverity.minor,
    status: IncidentStatus.resolved,
    timestamp: '12:41 UTC',
    decks: [
      restartFlowDeck.forIncident('inc_004'),
    ],
    logs: [
      LogEntry(
        timestamp: '12:41:08',
        level: LogLevel.info,
        message:
            'Queue depth recovering: 1,240 jobs remaining (down from 12,000)',
      ),
      LogEntry(
        timestamp: '12:52:17',
        level: LogLevel.info,
        message: 'All workers nominal — queue depth at 0, backlog cleared',
      ),
    ],
  ),
];
