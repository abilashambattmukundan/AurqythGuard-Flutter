import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ExpenseClaimsPage extends ConsumerStatefulWidget {
  const ExpenseClaimsPage({super.key});
  @override
  ConsumerState<ExpenseClaimsPage> createState() => _ExpenseClaimsPageState();
}

class _ExpenseClaimsPageState extends ConsumerState<ExpenseClaimsPage> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  String _currency = 'INR';
  bool _sending = false;
  PlatformFile? _proof;
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      ref.read(apiRepositoryProvider).list('/expenses/me');

  Future<void> _pickProof() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
    );
    if (result != null && mounted) {
      setState(() => _proof = result.files.single);
    }
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text);
    if (amount == null || amount <= 0 || _description.text.trim().isEmpty) {
      _message('Enter a valid amount and description.');
      return;
    }
    setState(() => _sending = true);
    try {
      final response = await ref.read(apiRepositoryProvider).post(
        '/expenses',
        data: {
          'amount': amount,
          'currency': _currency,
          'description': _description.text.trim(),
        },
      );
      final claim = Map<String, dynamic>.from(response.data as Map);
      final id = claim['id']?.toString();
      final hasProof = _proof?.path != null;
      if (hasProof && id != null) {
        try {
          final form = FormData.fromMap({
            'file': await MultipartFile.fromFile(
              _proof!.path!,
              filename: _proof!.name,
            ),
          });
          await ref.read(apiRepositoryProvider).dio.post(
            '/expenses/me/$id/evidence',
            data: form,
          );
        } catch (e) {
          _amount.clear();
          _description.clear();
          setState(() {
            _future = _load();
            _proof = null;
          });
          _message('Claim $id was submitted, but receipt upload failed: $e');
          return;
        }
      }
      _amount.clear();
      _description.clear();
      setState(() {
        _future = _load();
        _proof = null;
      });
      _message(hasProof
          ? 'Expense claim and receipt submitted.'
          : 'Expense claim submitted.');
    } catch (e) {
      _message('Expense submission failed: $e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(value)),
      );
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const SectionTitle(
        'Submit expense claim',
        subtitle: 'Submit a claim and track its approval status.',
      ),
      const SizedBox(height: 12),
      GlassCard(
        child: Column(
          children: [
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(labelText: 'Currency'),
              items: const ['INR', 'USD', 'AED', 'EUR', 'GBP']
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _currency = value ?? 'INR'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _sending ? null : _pickProof,
              icon: const Icon(Icons.attach_file),
              label: Text(_proof?.name ?? 'Attach optional receipt'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sending ? null : _submit,
                child: _sending
                    ? const CircularProgressIndicator()
                    : const Text('Submit claim'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const SectionTitle('My claims'),
      const SizedBox(height: 8),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return GlassCard(
              child: Text('Claims unavailable: ${snapshot.error}'),
            );
          }
          if ((snapshot.data ?? []).isEmpty) {
            return const GlassCard(
              child: Text(
                'No claims found.',
                style: TextStyle(color: AppColors.muted),
              ),
            );
          }
          return Column(
            children: snapshot.data!.map((claim) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${fieldValue(claim, ['amount'])} ${fieldValue(claim, ['currency'])}',
                  ),
                  subtitle: Text(fieldValue(claim, ['description'])),
                  trailing: Text(
                    fieldValue(claim, ['state']),
                    style: const TextStyle(
                      color: AppColors.cyan,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            )).toList(),
          );
        },
      ),
    ],
  );
}
