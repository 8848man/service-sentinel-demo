import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/incident.dart';
import '../mock/mock_data.dart';

final incidentListProvider =
    StateNotifierProvider<IncidentListNotifier, List<Incident>>(
        (ref) => IncidentListNotifier());

class IncidentListNotifier extends StateNotifier<List<Incident>> {
  IncidentListNotifier() : super(List.unmodifiable(mockIncidents));

  /// Move an incident to a new workflow status without touching its severity.
  void updateStatus(String id, IncidentStatus newStatus) {
    state = [
      for (final incident in state)
        if (incident.id == id) incident.copyWith(status: newStatus) else incident,
    ];
  }

  /// Terminal resolution via "Mark as Resolved". Records which deck closed it.
  void resolve(String id, String deckId) {
    state = [
      for (final incident in state)
        if (incident.id == id)
          incident.copyWith(
            status: IncidentStatus.resolved,
            resolvedByDeckId: deckId,
          )
        else
          incident,
    ];
  }
}

final selectedIncidentProvider = StateProvider<Incident?>((ref) => null);

final incidentPanelOpenProvider = StateProvider<bool>((ref) => false);
