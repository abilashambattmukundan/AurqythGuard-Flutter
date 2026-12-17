import 'package:material_ui/material_ui.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_data.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/notifications/push_registration_service.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends ConsumerState<ProfilePage> {
  late Future<Map<String, dynamic>> _future;
  bool _biometricEnabled = false, _biometricBusy = false;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).get('/identity/me'); _loadBiometric(); }
  Future<void> _loadBiometric() async { final value = await ref.read(sessionStoreProvider).biometricEnabled(); if (mounted) setState(() => _biometricEnabled = value); }
  Future<void> _toggleBiometric(bool enabled) async {
    setState(() => _biometricBusy = true);
    try {
      if (enabled) {
        final auth = LocalAuthentication();
        if (!await auth.isDeviceSupported() || !await auth.canCheckBiometrics) throw Exception('This device does not support biometric authentication.');
        final ok = await auth.authenticate(localizedReason: 'Enable secure biometric unlock for AurqythGuard', options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true));
        if (!ok) return;
      }
      await ref.read(sessionStoreProvider).setBiometricEnabled(enabled);
      if (mounted) setState(() => _biometricEnabled = enabled);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally { if (mounted) setState(() => _biometricBusy = false); }
  }
  Future<void> _logout() async {
    final store = ref.read(sessionStoreProvider);
    final refreshToken = await store.readRefreshToken();
    await PushRegistrationService.unregister(ref.read(apiRepositoryProvider).dio);
    try { await ref.read(apiRepositoryProvider).post('/identity/logout', data: {'refreshToken': refreshToken}); } catch (_) {}
    await store.clear();
    if (mounted) context.go('/login');
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('My profile', subtitle: 'Your organisation identity and account settings.'),
      const SizedBox(height: 16),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) const GlassCard(child: Text('Profile information is unavailable.'))
      else GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CircleAvatar(radius: 28, backgroundColor: AppColors.surfaceAlt, child: Icon(Icons.person, color: AppColors.cyan, size: 28)),
        const SizedBox(height: 12),
        Text(fieldValue(s.data!, ['displayName','name']), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4), Text(fieldValue(s.data!, ['email']), style: const TextStyle(color: AppColors.muted)),
        const Divider(height: 26),
        _line('Role', fieldValue(s.data!, ['role'])),
        _line('Company', fieldValue(s.data!, ['companyName','tenantName'])),
        _line('Branch', fieldValue(s.data!, ['branchName'])),
        _line('Employee ID', fieldValue(s.data!, ['employeeCode','employeeId'])),
      ])),
      const SizedBox(height: 12),
      GlassCard(child: SwitchListTile(
        value: _biometricEnabled,
        onChanged: _biometricBusy ? null : _toggleBiometric,
        title: const Text('Biometric unlock'),
        subtitle: const Text('Protect this saved session with your device biometrics.', style: TextStyle(color: AppColors.muted, fontSize: 11)),
        secondary: const Icon(Icons.fingerprint, color: AppColors.cyan),
      )),
      const SizedBox(height: 12),
      GlassCard(child: Column(children: [
        ListTile(leading: const Icon(Icons.receipt_long_outlined, color: AppColors.cyan), title: const Text('Payslips'), onTap: () => context.push('/payslips')),
        ListTile(leading: const Icon(Icons.description_outlined, color: AppColors.cyan), title: const Text('Documents'), onTap: () => context.push('/documents')),
        ListTile(leading: const Icon(Icons.support_agent, color: AppColors.cyan), title: const Text('Helpdesk'), onTap: () => context.push('/support')),
        ListTile(leading: const Icon(Icons.notifications_none, color: AppColors.cyan), title: const Text('Notifications'), onTap: () => context.push('/notifications')),
      ])),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: _logout, icon: const Icon(Icons.logout), label: const Text('Sign out')),
      const SizedBox(height: 10),
      const Text('AurqythGuard · Your data is governed by your organisation’s privacy and retention policy.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 10)),
    ]),
  );
  Widget _line(String label, String value) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12))), Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))]));
}
