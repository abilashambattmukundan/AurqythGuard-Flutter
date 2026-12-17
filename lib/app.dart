import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class AurqythGuardApp extends ConsumerWidget {
  const AurqythGuardApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'AurqythGuard',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    builder: (context, child) => MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink()),
    routerConfig: ref.watch(routerProvider),
  );
}
