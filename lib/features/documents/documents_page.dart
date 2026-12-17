import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key});
  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}
class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final _name = TextEditingController();
  bool _consent = false;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).list('/hr/documents/me'); }
  Future<void> _sign(String id) async {
    if (_name.text.trim().isEmpty || !_consent) return;
    try {
      await ref.read(apiRepositoryProvider).post('/hr/documents/$id/sign', data: {'signerName': _name.text.trim(), 'consent': true});
      setState(() => _future = ref.read(apiRepositoryProvider).list('/hr/documents/me'));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signature recorded by the document service.')));
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to sign this document.'))); }
  }
  @override
  void dispose() { _name.dispose(); super.dispose(); }
  String? finalUrl(Map<String, dynamic> row) { final value = row['documentUrl'] ?? row['downloadUrl']; return value is String && value.startsWith('https://') ? value : null; }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('My documents', subtitle: 'Review company documents and sign where requested.'),
      const SizedBox(height: 14),
      GlassCard(child: Column(children: [
        TextField(controller: _name, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Full legal name for signature')),
        CheckboxListTile(value: _consent, onChanged: (v) => setState(() => _consent = v ?? false), contentPadding: EdgeInsets.zero,
          title: const Text('I reviewed the document and consent to the electronic signature.', style: TextStyle(fontSize: 12))),
      ])),
      const SizedBox(height: 12),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) const GlassCard(child: Text('Documents could not be loaded.'))
      else if ((s.data ?? []).isEmpty) const GlassCard(child: Text('No documents require your attention.', style: TextStyle(color: AppColors.muted)))
      else ...s.data!.map((d) => Padding(padding: const EdgeInsets.only(bottom: 9), child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(fieldValue(d, ['title','documentType','name']), style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 5), Text(fieldValue(d, ['companyName','issuer']), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        finalUrl(d) != null ? TextButton.icon(onPressed: () => launchUrl(Uri.parse(finalUrl(d)!), mode: LaunchMode.externalApplication), icon: const Icon(Icons.open_in_new), label: const Text('Review document')) : const SizedBox.shrink(),
        const SizedBox(height: 9), Row(children: [
          Expanded(child: Text(fieldValue(d, ['status','signatureStatus']), style: const TextStyle(color: AppColors.cyan, fontSize: 11))),
          OutlinedButton(onPressed: _consent && _name.text.trim().isNotEmpty ? () => _sign(fieldValue(d, ['id'])) : null, child: const Text('Sign')),
        ]),
      ])))),
    ]),
  );
}
