import 'dart:async';
import 'package:material_ui/material_ui.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && _policy != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final policy = await ref.read(apiRepositoryProvider).get('/work-mode/policy');
      if (mounted) {
        setState(() {
          _policy = policy;
          _loading = false;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Work schedule could not be verified. Connect to your organisation service to continue.';
        });
      }
    }
  }

  bool get _active {
    final policy = _policy;
    if (policy == null) return false;
    if (policy['enabled'] == false ||
        policy['workModeEnabled'] == false ||
        policy['enforceWorkWindow'] == false) {
      return true;
    }
    if (policy['allowSelfServiceOutsideWorkWindow'] == true) return true;
    final start = (policy['startTime'] ?? policy['workStart'] ?? '').toString();
    final end = (policy['endTime'] ?? policy['workEnd'] ?? '').toString();
    return WorkSchedule.isWithinWindow(
      now: DateTime.now(),
      start: start,
      end: end,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.cyan),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, color: AppColors.amber, size: 32),
                const SizedBox(height: 12),
                const Text('Work policy unavailable', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _loading = true);
                    _load();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_active) return widget.child;

    final startTime = _policy?['startTime']?.toString() ?? '—';
    final endTime = _policy?['endTime']?.toString() ?? '—';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_clock_outlined, color: AppColors.cyan, size: 38),
              const SizedBox(height: 14),
              const Text('Work mode is currently locked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Your organisation allows access from $startTime to $endTime. This app will become available automatically during your assigned work window.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 12),
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: () {
                  setState(() => _loading = true);
                  _load();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Check schedule again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
