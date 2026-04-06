import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/resolve_deck.dart';

final selectedDeckProvider = StateProvider<ResolveDeck?>((ref) => null);

final checklistPanelOpenProvider = StateProvider<bool>((ref) => false);

// State: deckId → stepId → checked
final checklistProgressProvider =
    StateNotifierProvider<ChecklistNotifier, Map<String, Map<String, bool>>>(
        (ref) => ChecklistNotifier());

class ChecklistNotifier
    extends StateNotifier<Map<String, Map<String, bool>>> {
  ChecklistNotifier() : super({});

  /// Only initializes a deck if it has never been opened before.
  /// Existing step states are preserved.
  void loadDeck(ResolveDeck deck) {
    if (state.containsKey(deck.id)) return;
    state = {
      ...state,
      deck.id: {for (final s in deck.steps) s.id: false},
    };
  }

  void toggleStep(String deckId, String stepId) {
    final deckState = state[deckId] ?? {};
    state = {
      ...state,
      deckId: {...deckState, stepId: !(deckState[stepId] ?? false)},
    };
  }

  /// Full reset — called only after "Mark as Resolved".
  void reset() => state = {};

  bool isDeckComplete(String deckId) {
    final steps = state[deckId];
    if (steps == null || steps.isEmpty) return false;
    return steps.values.every((v) => v);
  }
}
