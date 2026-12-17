import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'work_schedule.dart';

class WorkModeGate extends ConsumerStatefulWidget {
  const WorkModeGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<WorkModeGate> createState() => _WorkModeGateState();
}
class _WorkModeGateState extends ConsumerState<WorkModeGate> with WidgetsBindingObserver {
  Map<String, dynamic>? _policy;
  bool _loading = true;
  String? _error;
  Timer? _clock;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); _load(); _clock = Timer.periodic(const Duration(seconds: 30), (_) { if (mounted && _policy != null) setState(() {}); }); }
  @override
  void dispose() { _clock?.cancel(); WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) { if (state == AppLifecycleState.resumed) _load(); }
  Future<void> _load() async {
    try {
      final p = await ref.read(apiRepositoryProvider).get('/work-mode/policy');
      if (mounted) setState(() { _policy = p; _loading = false; _error = null; });
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'Work schedule could not be verified. Connect to your organisation service to continue.'; });
    }
  }
  bool get _active {
    final p = _policy;
    if (p == null) return false;
    if (p['enabled'] == false || p['workModeEnabled'] == false || p['enforceWorkWindow'] == false) return true;
    if (p['allowSelfServiceOutsideWorkWindow'] == true) return true;
    final start = (p['startTime'] ?? p['workStart'] ?? '').toString();
    final end = (p['endTime'] ?? p['workEnd'] ?? '').toString();
    if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(start) || !RegExp(r'^\d{2}:\d{2}$').hasMatch(end)) return false;
    final now = TimeOfDay.now();
    final current = now.hour * 60 + now.minute;
    final from = int.parse(start.substring(0, 2)) * 60 + int.parse(start.substring(3));
    final to = int.parse(end.substring(0, 2)) * 60 + int.parse(end.substring(3));
    return from <= to ? current >= from && current <= to : current >= from || current <= to;
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(22), child: GlassCard(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, color: AppColors.amber, size: 32),
        const SizedBox(height: 12), const Text('Work policy unavailable', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8), Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        const SizedBox(height: 14), OutlinedButton.icon(onPressed: () { setState(() => _loading = true); _load(); }, icon: const Icon(Icons.refresh), label: const Text('Retry')),
      ],
    ))));
    if (_active) return widget.child;
    return Center(child: Padding(padding: const EdgeInsets.all(22), child: GlassCard(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.lock_clock_outlined, color: AppColors.cyan, size: 38),
        const SizedBox(height: 14),
        const Text('Work mode is currently locked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('Your organisation allows access from ${_policy?['startTime'] ?? '—'} to ${_policy?['endTime'] ?? '—'}. This app will become available automatically during your assigned work window.',
          textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 12)),
        const SizedBox(height: 14),
        TextButton.icon(onPressed: () { setState(() => _loading = true); _load(); }, icon: const Icon(Icons.refresh), label: const Text('Check schedule again')),
      ],
    ))));
  }
}
