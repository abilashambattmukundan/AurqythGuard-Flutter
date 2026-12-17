import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../../core/network/api_client.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_data.dart';
import '../../core/storage/attendance_outbox.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state.dart';
import '../../core/widgets/glass_card.dart';
import '../workmode/work_schedule.dart';

final attendanceOutboxProvider = Provider<AttendanceOutbox>((ref) => AttendanceOutbox(const FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
)));

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});
  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}
class _AttendancePageState extends ConsumerState<AttendancePage> {
  Map<String, dynamic>? _attendance, _policy, _office;
  bool _loading = true, _busy = false;
  String? _error, _qrValue;
  int _pending = 0;
  Timer? _clock;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  @override
  void initState() { super.initState(); _refresh(); _clock = Timer.periodic(const Duration(minutes: 1), (_) { if (mounted) setState(() {}); }); _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
    if (results.any((r) => r != ConnectivityResult.none)) _syncOutbox();
  }); }
  @override
  void dispose() { _clock?.cancel(); unawaited(_connectivitySubscription?.cancel()); super.dispose(); }
  Future<void> _refresh() async {
    setState(() { _loading = true; _error = null; });
    try {
      final api = ref.read(apiRepositoryProvider);
      final values = await Future.wait([api.get('/attendance/me'), api.get('/hr/office-location/employee'), api.get('/work-mode/policy')]);
      _attendance = values[0]; _office = values[1]; _policy = values[2];
      final outbox = await ref.read(attendanceOutboxProvider).pending();
      _pending = outbox.length;
    } catch (e) { _error = e.toString(); }
    if (mounted) setState(() => _loading = false);
  }
  bool get _withinWindow {
    final policy = _policy;
    if (policy == null) return false;
    if (policy['enabled'] == false || policy['workModeEnabled'] == false) return true;
    final start = (policy['startTime'] ?? policy['workStart'] ?? '').toString();
    final end = (policy['endTime'] ?? policy['workEnd'] ?? '').toString();
    if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(start) || !RegExp(r'^\d{2}:\d{2}$').hasMatch(end)) return false;
    return WorkSchedule.isWithinWindow(now: DateTime.now(), start: start, end: end);
  }
  Future<void> _scanQr() async {
    final value = await showModalBottomSheet<String>(context: context, isScrollControlled: true,
      builder: (_) => SizedBox(height: MediaQuery.sizeOf(context).height * .72, child: MobileScanner(
        onDetect: (capture) {
          final raw = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
          if (raw != null && raw.isNotEmpty) Navigator.of(context).pop(raw);
        },
      )));
    if (value != null && mounted) setState(() => _qrValue = value);
  }
  Future<Position> _position() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Enable location services to record attendance.');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception('Location permission is required for this attendance action.');
    }
    return Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 18)));
  }
  Future<void> _record(String action) async {
    if (!_withinWindow) { _show('Attendance is available only during your assigned work window.'); return; }
    if (_policy?['requireQrForAttendance'] == true && (_qrValue == null || _qrValue!.isEmpty)) { _show('Scan the required attendance QR challenge first.'); return; }
    setState(() => _busy = true);
    try {
      final position = AppConfig.demoMode ? null : await _position();
      final payload = {
        'latitude': position?.latitude ?? 0.0,
        'longitude': position?.longitude ?? 0.0,
        'accuracyMeters': position?.accuracy ?? 0.0,
        'locationSource': AppConfig.demoMode ? 'simulated-demo' : 'device-gps',
        'capturedAt': DateTime.now().toUtc().toIso8601String(),
        if (_qrValue != null) 'qrToken': _qrValue,
      };
      final idempotencyKey = const Uuid().v4();
      try {
        await ref.read(dioProvider).post('/attendance/$action', data: payload,
          options: Options(headers: {'Idempotency-Key': idempotencyKey}));
      } on DioException catch (e) {
        if (e.response != null) rethrow;
        await ref.read(attendanceOutboxProvider).enqueue(action, payload, idempotencyKey: idempotencyKey);
        _show('Connection unavailable. Attendance event saved securely for synchronization.');
      }
      _qrValue = null;
      await _refresh();
    } catch (e) { _show(e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _syncOutbox() async {
    try {
      final sent = await ref.read(attendanceOutboxProvider).synchronize((item) async {
        await ref.read(dioProvider).post('/attendance/${item['event']}', data: item['payload'],
          options: Options(headers: {'Idempotency-Key': item['idempotencyKey']}));
      });
      if (mounted && sent > 0) { _show('$sent offline attendance event(s) synchronized.'); await _refresh(); }
    } catch (_) { /* Keep pending events for a later retry. */ }
  }
  void _show(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
  @override
  Widget build(BuildContext context) => AsyncStateView(loading: _loading, error: _error, onRetry: _refresh,
    child: RefreshIndicator(color: AppColors.cyan, onRefresh: _refresh, child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('FIELD WORKSPACE', style: TextStyle(color: AppColors.cyan, letterSpacing: 1.7, fontSize: 10, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7), const Text('Good to see you.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5), const Text('Your workday, verified and in sync.', style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 20),
      GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(fieldValue(_office ?? {}, ['officeName','name'], fallback: 'Assigned office'), style: const TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [const Expanded(child: SectionTitle('Today’s attendance', subtitle: 'Fresh location is requested only when you check in or out.')), IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh, color: AppColors.muted))]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _timeTile('CHECK IN', fieldValue(_attendance ?? {}, ['checkInAt']))),
          const SizedBox(width: 10), Expanded(child: _timeTile('CHECK OUT', fieldValue(_attendance ?? {}, ['checkOutAt']))),
        ]),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: (_withinWindow ? AppColors.green : AppColors.amber).withValues(alpha: .08), borderRadius: BorderRadius.circular(10)),
          child: Row(children: [Icon(_withinWindow ? Icons.lock_open : Icons.lock_clock, color: _withinWindow ? AppColors.green : AppColors.amber, size: 17), const SizedBox(width: 9),
            Expanded(child: Text(_withinWindow ? 'Work mode is active for your assigned schedule.' : 'Work mode is inactive. Attendance actions are locked outside your assigned schedule.', style: const TextStyle(fontSize: 11, color: AppColors.muted)))])),
        const SizedBox(height: 14),
        OutlinedButton.icon(onPressed: _busy || !_withinWindow ? null : _scanQr, icon: const Icon(Icons.qr_code_scanner), label: Text(_qrValue == null ? 'Scan attendance QR (if required)' : 'QR challenge captured')),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: ElevatedButton.icon(onPressed: _busy || !_withinWindow || (_attendance?['checkInAt'] != null) ? null : () => _record('check-in'),
            icon: const Icon(Icons.login), label: const Text('Check in'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(onPressed: _busy || !_withinWindow || (_attendance?['checkInAt'] == null) || (_attendance?['checkOutAt'] != null) ? null : () => _record('check-out'),
            icon: const Icon(Icons.logout), label: const Text('Check out'))),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator(color: AppColors.cyan)),
      ])),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _metric('Attendance status', fieldValue(_attendance ?? {}, ['status', 'attendanceStatus']), Icons.verified_user_outlined)),
        const SizedBox(width: 10), Expanded(child: _metric('Offline events', '$_pending pending', Icons.sync)),
      ]),
      const SizedBox(height: 14),
      GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle('Privacy and device policy'),
        const SizedBox(height: 8),
        const Text('Location is collected for an explicit attendance or visit action, subject to your organisation’s disclosed work schedule and policy. The app does not attempt to disable other phone apps or monitor location outside the authorized work window.', style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
        const SizedBox(height: 8),
        TextButton.icon(onPressed: _pending == 0 ? null : _syncOutbox, icon: const Icon(Icons.sync), label: const Text('Synchronize pending attendance')),
      ])),
    ])));
  Widget _timeTile(String label, String value) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .025), borderRadius: BorderRadius.circular(11)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 9, color: AppColors.muted, letterSpacing: 1)), const SizedBox(height: 7), Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]));
  Widget _metric(String label, String value, IconData icon) => GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.cyan), const SizedBox(height: 12), Text(value, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 10))]));
}
