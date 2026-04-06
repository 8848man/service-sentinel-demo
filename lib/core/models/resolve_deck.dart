import 'checklist_step.dart';

class ResolveDeck {
  final String id;
  final String title;
  final List<ChecklistStep> steps;

  const ResolveDeck({
    required this.id,
    required this.title,
    required this.steps,
  });

  /// Creates an incident-owned copy with a scoped ID: "${incidentId}__${this.id}".
  /// The template ID is encoded in the suffix so it can be extracted when
  /// computing which templates haven't been used yet (Analyze More flow).
  ResolveDeck forIncident(String incidentId) => ResolveDeck(
        id: '${incidentId}__$id',
        title: title,
        steps: steps,
      );
}
