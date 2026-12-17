import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class PayslipsPage extends ConsumerStatefulWidget {
  const PayslipsPage({super.key});
  @override
  ConsumerState<PayslipsPage> createState() => _PayslipsPageState();
}
class _PayslipsPageState extends ConsumerState<PayslipsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).list('/hr/payroll/payslips/me'); }
  Future<void> _download(String id) async {
    try {
      final response = await ref.read(apiRepositoryProvider).dio.get('/hr/payroll/payslips/$id/download', options: Options(responseType: ResponseType.bytes));
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/payslip-$id.pdf');
      await file.writeAsBytes(response.data as List<int>, flush: true);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payslip saved to app documents: ${file.path}')));
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payslip download failed.'))); }
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('My payslips', subtitle: 'Your monthly salary statements and payroll records.'),
      const SizedBox(height: 16),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) GlassCard(child: Text('Payslips could not be loaded: ${s.error}'))
      else if ((s.data ?? []).isEmpty) const GlassCard(child: Text('No payslips available yet.', style: TextStyle(color: AppColors.muted)))
      else ...s.data!.map((p) => Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(child: Row(children: [
        const Icon(Icons.receipt_long_outlined, color: AppColors.cyan, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fieldValue(p, ['period','month','payPeriod']), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4), Text('Net pay: ${fieldValue(p, ['netPay','netSalary','amount'])}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ])),
        IconButton(onPressed: () => _download(fieldValue(p, ['id'])), icon: const Icon(Icons.download_outlined, color: AppColors.cyan)),
      ])))),
    ]),
  );
}
