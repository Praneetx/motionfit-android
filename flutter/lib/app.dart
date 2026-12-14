import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'core/strings.dart';
import 'core/theme/wise_theme.dart';

class MotionfitApp extends ConsumerWidget {
  const MotionfitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: motionfitTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
