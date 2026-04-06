import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/incident_provider.dart';
import '../core/providers/checklist_provider.dart';
import '../features/dashboard/dashboard_view.dart';
import '../features/incident/incident_panel.dart';
import '../features/checklist/checklist_panel.dart';

class SentinelScreen extends ConsumerWidget {
  const SentinelScreen({super.key});

  void _closeAll(WidgetRef ref) {
    ref.read(incidentPanelOpenProvider.notifier).state = false;
    ref.read(checklistPanelOpenProvider.notifier).state = false;
    ref.read(selectedIncidentProvider.notifier).state = null;
    ref.read(selectedDeckProvider.notifier).state = null;
    // Checklist progress intentionally preserved across open/close
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentOpen = ref.watch(incidentPanelOpenProvider);

    return Scaffold(
      body: Stack(
        children: [
          const DashboardView(),
          AnimatedOpacity(
            opacity: incidentOpen ? 0.4 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: IgnorePointer(
              ignoring: !incidentOpen,
              child: GestureDetector(
                onTap: () => _closeAll(ref),
                child: Container(color: Colors.black),
              ),
            ),
          ),
          const IncidentPanel(),
          const ChecklistPanel(),
        ],
      ),
    );
  }
}
