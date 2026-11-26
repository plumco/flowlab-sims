import 'package:flutter/material.dart';
import '../../core/contracts/simulator_module.dart';
import '../../models/simulator_meta.dart';
import 'screens/flow_testing_lab_screen.dart';

/// Module wrapper for FLOW TESTING LAB
class FlowTestingLabModule implements SimulatorModule {
  @override
  SimulatorMeta get meta => const SimulatorMeta(
        id: 'flow-testing-lab',
        title: 'FLOW TESTING LAB',
        subtitle: 'Material + Flow + Pressure Testing Lab - 5 Tests Inside',
        description:
            'Combined 3D Virtual Lab Room for PP, PVC & HDPE pipes. 5 Certified Tests: Hydrostatic Pressure, Tensile, Impact, Vicat/OIT, Density/MFR & Ring Stiffness per BS EN 1451-1:1998, IS 4985, and ISO 4427.',
        category: SimulatorCategory.drainage,
        status: SimulatorStatus.live,
        icon: Icons.biotech_rounded,
        tags: ['Material Testing', 'Hydrostatic', 'Tensile', 'Impact', 'Vicat', 'OIT', 'Ring Stiffness', 'BS EN 1451-1'],
        isFeatured: true,
      );

  @override
  Widget buildView(BuildContext context) {
    return const FlowTestingLabScreen();
  }

  @override
  List<Widget> buildHeaderActions(BuildContext context) => const [];

  @override
  void onActivate() {}

  @override
  void onDeactivate() {}
}
