import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _mfa = TextEditingController();
  bool _showPassword = false, _loading = false;
  String? _challengeId, _error;
  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      final dio = ref.read(dioProvider);
      final response = _challengeId == null
        ? await dio.post('/identity/login', data: {'email': _email.text.trim(), 'password': _password.text})
        : await dio.post('/identity/mfa/verify', data: {'challengeId': _challengeId, 'code': _mfa.text.trim()});
      final data = Map<String, dynamic>.from(response.data as Map);
      if (_challengeId == null && data['requiresMfa'] == true) {
        _challengeId = data['challengeId']?.toString();
        if (_challengeId == null) throw StateError('MFA challenge identifier missing.');
        setState(() {});
        return;
      }
      final session = Map<String, dynamic>.from((data['session'] as Map?) ?? data);
      final token = (session['accessToken'] ?? session['token'])?.toString();
      if (token == null || token.isEmpty) {
        throw StateError('Mobile API must return a short-lived access token.');
      }
      await ref.read(sessionStoreProvider).saveSession(token: token, profile: session);
      if (mounted) context.go('/home');
    } on DioException catch (e) {
      setState(() => _error = e.response?.statusCode == 401
        ? 'The email or password is incorrect.'
        : 'Unable to sign in. Check your connection or contact your administrator.');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Bad state: ', ''));
    } finally { if (mounted) setState(() => _loading = false); }
  }
  @override
  void dispose() { _email.dispose(); _password.dispose(); _mfa.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(children: [
      Positioned(top: -130, right: -80, child: _glow(280, AppColors.cyan)),
      Positioned(bottom: -160, left: -100, child: _glow(320, AppColors.violet)),
      SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.cyanBright, AppColors.cyan]),
                borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.shield_outlined, color: AppColors.bg, size: 26)),
              const SizedBox(width: 12),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('AURQYTH GUARD', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.6)),
                Text('FIELD INTELLIGENCE', style: TextStyle(fontSize: 9, color: AppColors.muted, letterSpacing: 2)),
              ]),
            ]),
            const SizedBox(height: 58),
            const Text('Bring clarity to', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.1)),
            const Text('every move.', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.cyan)),
            const SizedBox(height: 12),
            const Text('Your secure workspace for attendance, visits and trusted field operations.',
              style: TextStyle(color: AppColors.muted, height: 1.5)),
            const SizedBox(height: 30),
            GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_challengeId == null ? 'Sign in to your workspace' : 'Verify your identity',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
              const Text('Use the account provided by your organisation.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 22),
              if (_challengeId == null) ...[
                const Text('Work email'),
                const SizedBox(height: 7),
                TextField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.username], decoration: const InputDecoration(hintText: 'you@company.com')),
                const SizedBox(height: 16),
                const Text('Password'),
                const SizedBox(height: 7),
                TextField(controller: _password, obscureText: !_showPassword, autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(hintText: 'Enter your password', suffixIcon: IconButton(
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility)))),
              ] else ...[
                const Text('Authentication code'),
                const SizedBox(height: 7),
                TextField(controller: _mfa, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'One-time verification code')),
                TextButton(onPressed: () => setState(() { _challengeId = null; _mfa.clear(); }), child: const Text('Back to sign in')),
              ],
              if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: const TextStyle(color: AppColors.red))],
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _loading ? null : _submit, child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(_challengeId == null ? 'Sign in securely' : 'Verify and continue')),
              const SizedBox(height: 16),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined, size: 15, color: AppColors.green),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Protected sign-in · Organisation-managed access',
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ])),
            const SizedBox(height: 24),
            const Center(child: Text('© AurqythGuard · Secure field operations', style: TextStyle(color: AppColors.muted, fontSize: 10))),
          ],
        ))),
      )),
    ]),
  );
  Widget _glow(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: .07),
      boxShadow: [BoxShadow(color: color.withValues(alpha: .12), blurRadius: 90, spreadRadius: 25)]));
}
