import 'package:material_ui/material_ui.dart';

/// The API currently enforces schedule and branch policy on protected commands.
/// It does not expose a self-service work-mode policy endpoint, so the client
/// must not block the employee workspace based on a guessed endpoint.
class WorkModeGate extends StatelessWidget {
  const WorkModeGate({super.key,required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context)=>child;
}
