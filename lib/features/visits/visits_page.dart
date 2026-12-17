import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class VisitsPage extends StatelessWidget {
  const VisitsPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiTabbedPage(
    title: 'Customer visits',
    subtitle: 'Assigned field activity, verification and evidence.',
    tabs: [
      ApiTabSpec(label: 'Visits', title: 'Assigned visits', subtitle: 'Your planned and recorded customer visits.', endpoint: '/visits', icon: Icons.location_on_outlined, emptyMessage: 'No visits are assigned to you.'),
      ApiTabSpec(label: 'Discovery', title: 'Customer discovery', subtitle: 'New customer discovery items in your permitted scope.', endpoint: '/customers/discovery', icon: Icons.person_search_outlined, emptyMessage: 'No discovery items are available.'),
      ApiTabSpec(label: 'Lifecycle', title: 'Visit lifecycle', subtitle: 'Visit progress and lifecycle events.', endpoint: '/visits/lifecycle', icon: Icons.timeline, emptyMessage: 'No lifecycle events are available.'),
      ApiTabSpec(label: 'Evidence', title: 'Visit evidence', subtitle: 'Evidence linked to your permitted visit records.', endpoint: '/visits/evidence', icon: Icons.fact_check_outlined, emptyMessage: 'No visit evidence is available.'),
      ApiTabSpec(label: 'Challenges', title: 'Verification challenges', subtitle: 'Active QR and OTP verification challenges.', endpoint: '/verification/challenges', icon: Icons.qr_code_2, emptyMessage: 'No active verification challenges.'),
      ApiTabSpec(label: 'Customer QR', title: 'Customer QR codes', subtitle: 'Customer QR records available to your permitted scope.', endpoint: '/customers/qr-codes', icon: Icons.qr_code, emptyMessage: 'No customer QR codes are available.'),
    ],
  );
}
