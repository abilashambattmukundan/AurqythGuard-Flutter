import 'package:flutter/material.dart';
import '../common/api_list_page.dart';
class VisitsPage extends StatelessWidget {
  const VisitsPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(
    title: 'My field visits',
    subtitle: 'Assigned customer visits and verified activity.',
    endpoint: '/visits',
    icon: Icons.location_on_outlined,
    emptyMessage: 'No visits are assigned to you right now.',
  );
}
